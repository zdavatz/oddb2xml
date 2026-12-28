module Oddb2xml
  # Compensates for known data-quality issues in upstream Refdata.Articles.xml
  # before they reach the generated output. Each fix is opt-in and guarded by
  # a heuristic against Swissmedic data so we never alter genuine combination
  # products. See GitHub issue #112 for the catalogue of upstream problems.
  module RefdataCleanup
    DOSE_TOKEN = /\d+(?:[.,]\d+)?\s*(?:mg|µg|mcg|g|ml|UI|U\.I\.|IE|%)/i
    # Matches "<dose> / <same dose> /" – the templating bug where Refdata
    # repeats the strength once. The backreference \1 only matches when the
    # exact same dose string appears twice, which keeps real combos
    # (e.g. PHESGO 600 mg / 600 mg / 10 ml) safe – those are caught by the
    # single_substance? guard, but the literal-match also acts as a backstop.
    DOUBLE_DOSE_RE = /(#{DOSE_TOKEN})\s*\/\s*\1\s*\/\s*/

    # A Swissmedic compositions cell like "mirtazapinum" indicates a mono
    # product; "atovaquonum, proguanili hydrochloridum" or
    # "pertuzumabum, trastuzumabum" indicates a real combination.
    def self.single_substance?(swissmedic_substance)
      return false if swissmedic_substance.nil?
      str = swissmedic_substance.to_s.strip
      return false if str.empty?
      !str.include?(",")
    end

    # Removes the duplicated dose token in mono products. Returns the
    # cleaned description, or the original string if no change applies.
    def self.fix_double_dose(desc, swissmedic_substance)
      return desc if desc.nil? || desc.empty?
      return desc unless DOUBLE_DOSE_RE.match?(desc)
      return desc unless single_substance?(swissmedic_substance)
      desc.sub(DOUBLE_DOSE_RE, '\1 / ')
    end

    # Case #13 (issue #112): a handful of products spell the galenic form out
    # in full ("RINVOQ Retardtabletten 30 mg 28 Stk") while the Refdata house
    # style abbreviates it everywhere else ("Ret Tabl", 940 other DE names).
    # Normalise the spelled-out form to the abbreviation so the outliers match
    # the convention. The keys are German-only words (FR/IT use "comprimé …" /
    # "compresse …"), so applying this to FR/IT descriptions is a safe no-op.
    GALENIC_NORMALISATIONS = {
      /\bRetardtabletten\b/ => "Ret Tabl"
    }.freeze

    # Normalises spelled-out German galenic forms to the Refdata house-style
    # abbreviation. Returns the cleaned description, or the original string if
    # no rule applies.
    def self.normalize_galenic_form(desc)
      return desc if desc.nil? || desc.empty?
      GALENIC_NORMALISATIONS.reduce(desc) { |result, (re, repl)| result.gsub(re, repl) }
    end

    # The following three fixes reconstruct dose information that Refdata
    # dropped from <FullName>, sourcing the authoritative values from the
    # Swissmedic "Zugelassene Packungen" composition string (already loaded as
    # pack[:composition_swissmedic], keyed by the same SwissmedicNo8). See
    # issue #112 cases #4 (missing strength), #6 (missing 2nd combo component)
    # and #7 (missing injection volume).
    #
    # Each fix is scoped to an explicit allow-list of Swissmedic registration
    # numbers (IKSNR, the first 5 digits of the no8). A blanket heuristic is
    # NOT safe: a dry run over the full Refdata feed mis-fired on hundreds of
    # legitimate names — combination detection grabbed sodium counter-ion doses
    # ("KEPPRA … / 2.8 mg"), the missing-strength rule fired on strength-less
    # phyto/powder products ("IMPORTAL Pulver"), and the volume rule corrupted
    # concentration names ("CIMZIA 200 mg/ml"). Restricting to the catalogued
    # registrations keeps the Swissmedic-derived value while touching only the
    # known-bad products. Add an IKSNR here once a new case is confirmed.
    COMBO_DOSE_IKSNR = %w[65280].freeze      # #6 ATOVAQUON PLUS Spirig HC
    MISSING_DOSE_IKSNR = %w[62568].freeze    # #4 CETIRIZIN Spirig HC
    MISSING_VOLUME_IKSNR = %w[69696].freeze  # #7 MOUNJARO KwikPen

    def self.iksnr_of(no8)
      no8.to_s[0, 5]
    end

    # Builds a whitespace-tolerant matcher for a normalised dose value like
    # "250 mg" so it also matches "250mg" in a description.
    def self.dose_regex(dose)
      m = dose.to_s.match(/\A([\d.,]+)\s*(.+?)\s*\z/)
      return /#{Regexp.escape(dose.to_s)}/i unless m
      /(?<![\d.,])#{Regexp.escape(m[1])}\s*#{Regexp.escape(m[2])}/i
    end

    # Returns the dose token that belongs to a named active substance in the
    # Swissmedic composition, normalised to "<number> <unit>" (e.g.
    # dose_for_substance(comp, "atovaquonum") => "250 mg"). Matches within the
    # comma-delimited segment that names the substance so excipient doses are
    # never picked up. Returns nil if absent.
    def self.dose_for_substance(composition, substance)
      return nil if composition.nil? || substance.nil?
      key = substance.to_s.strip[/\A[A-Za-zÀ-ÿ]+/]
      return nil if key.nil? || key.empty?
      composition.split(",").each do |segment|
        next unless /\b#{Regexp.escape(key)}/i.match?(segment)
        m = segment.match(DOSE_TOKEN)
        next unless m
        parts = m[0].match(/\A([\d.,]+)\s*(.+?)\s*\z/)
        return parts ? "#{parts[1]} #{parts[2]}" : m[0].strip
      end
      nil
    end

    # Case #6: a real combination product whose Refdata description carries
    # only the first component's strength (e.g. "ATOVAQUON PLUS … 250 mg …").
    # Appends the second active's strength from Swissmedic, producing
    # "… 250 mg / 100 mg …". No-op for mono products, 3+ component combos, or
    # when the second strength is already present.
    def self.fix_missing_combo_dose(desc, swissmedic_substance, composition, no8)
      return desc if desc.nil? || desc.empty?
      return desc unless COMBO_DOSE_IKSNR.include?(iksnr_of(no8))
      return desc if single_substance?(swissmedic_substance)
      subs = swissmedic_substance.to_s.split(",").map(&:strip)
      return desc unless subs.size == 2
      d1 = dose_for_substance(composition, subs[0])
      d2 = dose_for_substance(composition, subs[1])
      return desc unless d1 && d2
      return desc unless dose_regex(d1).match?(desc)
      return desc if dose_regex(d2).match?(desc)
      desc.sub(dose_regex(d1)) { |hit| "#{hit} / #{d2}" }
    end

    # Case #4: a mono product whose Refdata description carries NO strength at
    # all (e.g. "CETIRIZIN Spirig HC Filmtabl 10 Stk"). Inserts the single
    # active's strength from Swissmedic before the trailing "<count> <unit>"
    # group → "CETIRIZIN Spirig HC Filmtabl 10 mg 10 Stk". No-op when a
    # strength is already present or no trailing pack count exists.
    def self.fix_missing_dose(desc, swissmedic_substance, composition, no8)
      return desc if desc.nil? || desc.empty?
      return desc unless MISSING_DOSE_IKSNR.include?(iksnr_of(no8))
      return desc unless single_substance?(swissmedic_substance)
      return desc if DOSE_TOKEN.match?(desc)
      dose = dose_for_substance(composition, swissmedic_substance)
      return desc unless dose
      return desc unless /\s\d[\d.,']*\s+\S+\s*\z/.match?(desc)
      desc.sub(/(\s)(\d[\d.,']*\s+\S+\s*)\z/, "\\1#{dose} \\2")
    end

    # Case #7: an injectable pen/solution whose Refdata description gives the
    # strength but not the per-pen volume (e.g. "MOUNJARO KwikPen Inj Lös
    # 7.5 mg 1 Stk"). Appends "/<vol> ml" taken from the Swissmedic
    # composition ("… pro 0.6 ml …") → "… 7.5 mg/0.6 ml 1 Stk". Only fires for
    # injectable forms that have no volume anywhere in the name yet.
    def self.fix_missing_volume(desc, composition, no8)
      return desc if desc.nil? || desc.empty?
      return desc unless MISSING_VOLUME_IKSNR.include?(iksnr_of(no8))
      return desc unless /\b(?:Inj|Fertpen|Injektor|stylo|sol\b)/i.match?(desc)
      return desc if /\d\s*ml\b/i.match?(desc)
      vol = composition.to_s[/\bpro\s+([\d.,]+)\s*ml\b/i, 1]
      return desc unless vol
      m = desc.match(/\d+(?:[.,]\d+)?\s*mg/i)
      return desc unless m
      desc.sub(m[0], "#{m[0]}/#{vol} ml")
    end

    METOJECT_IKSNR = %w[65672].freeze  # #1 METOJECT Autoinjektor

    # Localised "<pen> … <count> <unit>" suffix, selected by the galenic-form
    # token Refdata uses per language. The "<brand> Autoinjektor <dose>/<vol>"
    # prefix is identical across DE/FR/IT, so only the suffix is localised.
    METOJECT_SUFFIX = {
      /\bInj Lös\b/ => ["Fertpen", "Stk"],         # DE
      /\binj sol\b/ => ["stylo pré", "pce"],       # FR
      /\bsol inj\b/ => ["penna preriempita", "pz"] # IT
    }.freeze

    # Case #1: every METOJECT Autoinjektor name is truncated at Refdata's
    # 50-char limit, carrying a redundant strength in the (often cut) tail
    # ("METOJECT Autoinjektor 10 mg/0.2 ml Inj Lös 10 mg 1"). Rebuild from the
    # intact prefix plus the authoritative Swissmedic pack size →
    # "METOJECT Autoinjektor 10 mg/0.2 ml Fertpen 1 Stk" (localised for FR/IT).
    # Scoped to the METOJECT registration; idempotent once Refdata stops
    # truncating (the rebuilt name no longer carries the redundant tail).
    def self.fix_truncated_metoject(desc, no8, size)
      return desc if desc.nil? || desc.empty?
      return desc unless METOJECT_IKSNR.include?(iksnr_of(no8))
      return desc if size.nil? || size.to_s.empty?
      m = desc.match(%r{\A(METOJECT Autoinjektor \d[\d.]* mg/\d[\d.]* ml)\b})
      return desc unless m
      suffix = METOJECT_SUFFIX.find { |re, _| re.match?(desc) }
      return desc unless suffix
      pen, unit = suffix.last
      "#{m[1]} #{pen} #{size} #{unit}"
    end

    VERACTIV_VITD3_IKSNR = %w[57690].freeze  # #3 VERACTIV Vitamin D3 Wild

    # Case #3 (partial): the VERACTIV Vitamin D3 drops are truncated at 50
    # chars, losing the final "l" of the volume ("… 20'000 U.I. 10m" → "10ml").
    # Restore it. The French wording ("Huile", drop-form codes) in the German
    # name is a separate upstream issue and is left untouched. Scoped to the
    # registration; a no-op once the volume already ends in "ml".
    def self.fix_truncated_volume_unit(desc, no8)
      return desc if desc.nil? || desc.empty?
      return desc unless VERACTIV_VITD3_IKSNR.include?(iksnr_of(no8))
      desc.sub(/(\d)\s*m\z/, '\1ml')
    end

    # Refdata sometimes carries a wrong pack volume in the German name only,
    # while the French and Italian names of the same article agree with each
    # other and with ZurRose/BAG. Seen September 2026 (reported by zollsoft):
    #   7680583140053 DE "PRIVIGEN 10% Inf Lös 200 ml Dfl"   FR/IT "400 ml"
    #   7680578510052 DE "FERINJECT … 1000 mg 10 ml …"       FR/IT "20 ml"
    #   7680693600058 VIYANA, 7680694120050 FERYXA           same as FERINJECT
    # A scan of all 16'971 Refdata articles found exactly these four, all
    # confirmed wrong by ZurRose transfer.dat. The guard is strict: each name
    # must carry exactly one standalone "<n> ml" (a concentration like
    # "mg/ml" or "1000 mg/20ml" is not standalone), FR and IT must agree, and
    # only the number in DE is replaced.
    ML_TOKEN = %r{(?<![/\d.,])(\d+(?:[.,]\d+)?)(\s*ml)\b}i

    def self.fix_german_volume_from_fr_it(de, fr, it)
      return de if [de, fr, it].any? { |d| d.nil? || d.empty? }
      de_ml = de.scan(ML_TOKEN)
      fr_ml = fr.scan(ML_TOKEN)
      it_ml = it.scan(ML_TOKEN)
      return de unless de_ml.size == 1 && fr_ml.size == 1 && it_ml.size == 1
      want = fr_ml.first.first.tr(",", ".")
      return de unless it_ml.first.first.tr(",", ".") == want
      return de if de_ml.first.first.tr(",", ".") == want
      de.sub(ML_TOKEN) { "#{fr_ml.first.first}#{$2}" }
    end

    # Seasonal flu vaccines (ATC J07BB) get new pack codes every season, and
    # until 2025/2026 Refdata wrote the season into the name ("FLUARIX TETRA
    # m sep Nad 2025/2026 0.5 ml"). The registrations of the 2026/2027 season
    # dropped it: "FLUARIX Inj Susp Fertspr 15 µg 10 Stk", likewise INFLUVAC,
    # EFLUELDA TIV and FLUCELVAX (only VAXIGRIP kept it). Practices can then
    # not tell the current vaccine from last year's (Vitabyte, December 2026).
    # ZurRose transfer.dat still names the season for the same GTIN
    # ("FLUARIX Inj Susp 2026/2027 10 Fertspr 0.5 ml"), so it is copied into
    # the German Refdata name: after the word that precedes it in the ZurRose
    # name when the Refdata name has that word too, else after the brand.
    # Guards: J07BB only, the Refdata name has no season yet, the ZurRose name
    # carries exactly one and starts with the same brand word.
    SEASON_TOKEN = %r{(?<![\d/])(?:19|20)\d{2}/(?:\d{2}|(?:19|20)\d{2})(?![\d/])}

    def self.add_flu_season(desc, atc, zurrose_desc)
      return desc if desc.nil? || desc.empty? || zurrose_desc.nil? || zurrose_desc.empty?
      return desc unless atc.to_s.start_with?("J07BB")
      return desc if desc.match?(SEASON_TOKEN)
      seasons = zurrose_desc.scan(SEASON_TOKEN)
      return desc unless seasons.size == 1
      words = desc.split(" ")
      return desc unless words.first.casecmp?(zurrose_desc.split(" ").first.to_s)
      season = seasons.first
      before = zurrose_desc[0, zurrose_desc.index(season)].split(" ").last
      at = before && words.index { |w| w.casecmp?(before) }
      at = 0 if at.nil?
      (words[0..at] + [season] + words[(at + 1)..]).join(" ")
    end
  end
end
