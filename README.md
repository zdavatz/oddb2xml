# oddb2xml

[![Build Status](https://github.com/zdavatz/oddb2xml/workflows/Ruby/badge.svg)](https://github.com/zdavatz/oddb2xml/actions)

* oddb2xml -a nonpharma -o fi

creates the following xml files:

* oddb_substance.xml
* oddb_limitation.xml
* oddb_interaction.xml
* oddb_code.xml
* oddb_product.xml
* oddb_article.xml
* oddb_fi.xml
* oddb_fi_product.xml

and

* oddb2xml -f dat
* oddb2xml -f dat -a nonpharma

creates .dat files according to ([IGM-11](http://dev.ywesee.com/uploads/att/IGM.pdf)). IGM-11 describes the structure of the zurrose_transfer.dat.

* oddb.dat
* oddb_with_migel.dat

the files are using [Refdata](https://files.refdata.ch/simis-public-prod/Articles/1.0/Refdata.Articles.zip), [BAG-XML](http://bag.e-mediat.net/SL2007.Web.External/Default.aspx?webgrab=ignore) and [Swissmedic](https://www.swissmedic.ch/de/therapeutic-products-lists-data/listen-und-verzeichnisse/verzeichnisse-humanarzneimittel.html) as sources.

The following additional data is in the files:

* [Wirkstoffe](http://bag.e-mediat.net/SL2007.Web.External/File.axd?file=XMLPublications.zip) (BAG XML)
* [Kühlkette](http://www.swissmedic.ch/daten/00080/00254/index.html?lang=de&download=NHzLpZeg7t,lnp6I0NTU042l2Z6ln1acy4Zn4Z2qZpnO2Yuq2Z6gpJCDdH57e2ym162epYbg2c_JjKbNoKOn6A--) (Swissmedic)
* [Orphan Drugs](https://www.swissmedic.ch/de/therapeutic-products-lists-data/listen-und-verzeichnisse/verzeichnisse-humanarzneimittel.html) (Swissmedic)
* [FI: de, fr](http://download.swissmedicinfo.ch) (Swissmedic)
* Limitation-Texte (BAG XML)
* Interaktionen [EPha.ch](http://epha.ch)
* [Betäubungsmittel](http://www.swissmedic.ch/produktbereiche/00447/00536/index.html?lang=de&download=NHzLpZeg7t,lnp6I0NTU042l2Z6ln1acy4Zn4Z2qZpnO2Yuq2Z6gpJCDdH1,fWym162epYbg2c_JjKbNoKSn6A--&.pdf) und psychotrope Stoffe (Swissmedic)
* Non-Pharma from Refdata and Suppliers (swissINDEX)

The top elements of all XML files have a SHA256 attribute over their content. The content corresponds to Nokogiris text method of the node which is essentially join by "\n" + some whitespaces of each element.
Consumers of the data file may use it to check whether they have to replace the corresponding nodes.

Generating files for Elexis Artikelstamm is discussed in the [Readme for the Artikelstamm](artikelstamm.md)


## usage

Ready-made files are built nightly and published on
<https://mediupdatexml.oddb.org>, e.g. using
`wget https://mediupdatexml.oddb.org/default/oddb_article.xml`. See
[Deployment](#deployment-the-mediupdatexmloddborg-download-site) for what the
site publishes and how it is generated.

HIN's [MEDIupdate XML](https://www.hin.ch/de/services/mediupdate-xml.cfm#section_2)
page links straight to those URLs — it does not host a copy of its own.

The old mirror at `https://download.hin.ch/download/oddb2xml` is **not linked
from anywhere any more** and has not been updated since June 2026 (it still
serves the build of 22.06.2026, `GENERATED_BY="oddb2xml 3.0.25"`) — the job
feeding it stopped with the old server. It still answers `200` with
plausible-looking data, which is exactly what makes it dangerous. Don't use it,
see [issue #127](https://github.com/zdavatz/oddb2xml/issues/127).

see `--help`.

```
    /opt/src/oddb2xml/bin/oddb2xml version 3.0.16
    Usage:
    oddb2xml [option]
      produced files are found under data
    -a, --append              Additional target nonpharma
    -r, --artikelstamm        Create Artikelstamm Version 6 for Elexis >= 3.1
    --artikelstamm-v5         Additionally create the legacy Artikelstamm Version 5
                                                          (without the <ARTSL> BAG indication codes).
                                                          Implies --artikelstamm.
    -c, --compress-ext=<s>    format F. {tar.gz|zip}
    -e, --extended            pharma, non-pharma plus prices and non-pharma from zurrose.
                                                          Products without EAN-Code will also be listed.
                                                          File oddb_calc.xml will also be generated
    --fhir                    Use FHIR NDJSON format from FOPH/BAG instead of XML
                                                          from Spezialitätenliste. Downloads per-language
                                                          NDJSON files (de, fr, it) from epl.bag.admin.ch.
                                                          Default ON for -e/--extended and -b/--firstbase
                                                          since June 2026; disable with --no-fhir.
    --fhir-url=<s>            Specific FHIR NDJSON URL to download (implies --fhir)
    -f, --format=<s>          File format F, default is xml. {xml|dat}
                                                          If F is given, -o option is ignored. (Default: xml)
    -i, --include             Include target option for ean14  for 'dat' format.
                                                          'xml' format includes always ean14 records.
    -I, --increment=<i>       Increment price by x percent. Forces -f dat -p zurrose.
                                                          create additional field price_resellerpub as
                                                          price_extfactory incremented by x percent (rounded to the next 0.05 francs)
                                                          in oddb_article.xml. In generated zurrose_transfer.dat PRPU is set to this price
                                                          Forces -f dat -p zurrose.
    -o, --fi                  Optional fachinfo output.
    -p, --price               Price source (transfer.dat) from ZurRose
    -r, --rogger              Prefer the German article names from the Rogger list
                                                          (Vitabyte/Zur Rose name-conflict corrections, fetched
                                                          directly from the shared 'Rogger Mediliste' Google Sheet)
    -t, --tag-suffix=<s>      XML tag suffix S. Default is none. [A-z0-9]
                                                          If S is given, it is also used as prefix of filename.
    -x, --context=<s>         {product|address}. product is default. (Default: product)
    -l, --calc                create only oddb_calc.xml with GTIN, name and galenic information
    -s, --skip-download       skips downloading files it the file is already under downloads.
                                                          Downloaded files are saved under downloads
    --log                     log important actions
    -u, --use-ra11zip=<s>     Use the ra11.zip (a zipped transfer.dat from Galexis)
    -b, --firstbase           Build all NONPHARMA articles on firstbase
                                                          (GS1 Switzerland CSV from id.gs1.ch)
    -v, --version             Print version and exit
    -h, --help                Show this message
```

## Option examples

```
$ oddb2xml -t md                        # => md_article.xml, md_product.xml, md_substance.xml
$ oddb2xml -a nonpharma -t md -c tar.gz # => md_xml_dd.mm.yyyy_hh.mm.tar.gz
$ oddb2xml -f dat                       # => oddb.dat
$ oddb2xml -f dat -a nonpharma          # => oddb_with_migel.dat
$ oddb2xml -e                           # => oddb_article.xml (FHIR source by default since June 2026)
$ oddb2xml -e --no-fhir                  # => oddb_article.xml using the old BAG-XML Spezialitätenliste
$ oddb2xml -e -r                        # => oddb_article.xml with the Rogger-list article names
```

output.

```
$ oddb2xml
DE
        Pharma products: 14801
FR
        Pharma products: 14801
```

## Supported ruby version

You will need Ruby >= 3.2. Current development happens on Ruby 3.3 (`.ruby-version`).
CI runs on Ruby 3.2, 3.3 and 4.1 via GitHub Actions — see the badge above for the latest spec results. On Ruby 4.x use 3.0.42 or later (earlier versions miss the `ostruct` dependency and fail to load).
Ruby 3.0 and 3.1 dropped out with the dependency update of February 2026 (`public_suffix` 7 needs 3.2), and both are end-of-life.


## XSD files

The file oddb2xml.xsd was manually created by merging the output of the xmlbeans tools inst2xsd and trang

* http://xmlbeans.apache.org/docs/2.0.0/guide/tools.html#inst2xsd
* http://www.thaiopensource.com/relaxng/trang.html

Running rake spec will validated the XML-files generated during the tests using the Nokogiri validator.
We have two XSD files. One for oddb_calc.xml and one for the rest.

Manually you can also validate (assuming that you have installed the xmlbeans tools) all generated XML-files using

* xsdvalidate oddb_calc.xsd oddb_article.xml oddb_calc.xml
* xsdvalidate oddb2xml.xsd oddb_article.xml oddb_code.xml oddb_interaction.xml oddb_product.xml oddb_substance.xml

## XML files

xml files generated are:

* oddb_substance.xml
* oddb_limitation.xml
* oddb_interaction.xml
* oddb_code.xml
* oddb_product.xml
* oddb_article.xml
* oddb_fi.xml
* oddb_fi_product.xml

### article.xml

oddb2xml creates article.xml as oddb_article.xml by default.

```
<?xml version="1.0" encoding="utf-8"?>
<ARTICLE xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://wiki.oddb.org/wiki.php?pagename=Swissmedic.Datendeklaration" CREATION_DATETIME="2015-09-09T09:50:28+0000" PROD_DATE="2015-09-09T09:50:28+0000" VALID_DATE="2015-09-09T09:50:28+0000">
  <ART DT="2015-09-09 00:00:00 +0000" SHA256="896dd24bfb4cfd56dcfd3709150da9b652626a430adefbe57cb405a9d46684c6">
    <REF_DATA>1</REF_DATA>
    <PHAR>2731179</PHAR>
    <SMCAT>D</SMCAT>
    <SMNO>16105058</SMNO>
    <PRODNO>161051</PRODNO>
    <VAT>2</VAT>
    <SALECD>A</SALECD>
    <CDBG>N</CDBG>
    <BG>N</BG>
    <DSCRD>HIRUDOID Creme 3 mg/g 40 g</DSCRD>
    <DSCRF>HIRUDOID crème 3 mg/g 40 g</DSCRF>
    <SORTD>HIRUDOID CREME 3 MG/G 40 G</SORTD>
    <SORTF>HIRUDOID CRèME 3 MG/G 40 G</SORTF>
    <SYN1D>Hirudoid</SYN1D>
    <SYN1F>Hirudoid</SYN1F>
    <SLOPLUS>2</SLOPLUS>
    <ARTCOMP>
      <COMPNO>7601001002258</COMPNO>
    </ARTCOMP>
    <ARTBAR>
      <CDTYP>E13</CDTYP>
      <BC>7680161050583</BC>
      <BCSTAT>A</BCSTAT>
    </ARTBAR>
    <ARTPRI>
      <PTYP>PEXF</PTYP>
      <PRICE>4.768575</PRICE>
    </ARTPRI>
    <ARTPRI>
      <PTYP>PPUB</PTYP>
      <PRICE>8.8</PRICE>
    </ARTPRI>
    <ARTPRI>
      <PTYP>ZURROSE</PTYP>
      <PRICE>4.77</PRICE>
    </ARTPRI>
    <ARTPRI>
      <PTYP>ZURROSEPUB</PTYP>
      <PRICE>8.80</PRICE>
    </ARTPRI>
    <ARTINS>
      <NINCD>10</NINCD>
    </ARTINS>
  </ART>
  ...
  <RESULT>
    <OK_ERROR>OK</OK_ERROR>
    <NBR_RECORD>14801</NBR_RECORD>
    <ERROR_CODE/>
    <MESSAGE/>
  </RESULT>
</ARTICLE>
```

### product.xml

For example, if `-t _swiss` is given then oddb2xml creates product.xml as swiss_product.xml.

```
<?xml version="1.0" encoding="utf-8"?>
<PRODUCT_SWISS xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://wiki.oddb.org/wiki.php?pagename=Swissmedic.Datendeklaration" CREATION_DATETIME="2012-11-21T13:01:29.5903756+0900" PROD_DATE="2012-11-21T13:01:29.5903756+0900" VALID_DATE="2012-11-21T13:01:29.5903756+0900">
  <PRD_SWISS DT="" SHA256="aa82eee2d542787cf2cb8b7f17d748223ec723b935ce20cd29d89e284d16fea1">
    <GTIN>7680353660163</GTIN>
    <PRODNO>353661</PRODNO>
    <DSCRD>KENDURAL Depottabl 30 Stk</DSCRD>
    <DSCRF>KENDURAL cpr dépot 30 pce</DSCRF>
    <ATC>B03AE10</ATC>
    <IT>06.07.1.</IT>
    <CPT>
      <CPTCMP>
        <LINE>0</LINE>
        <SUBNO>5</SUBNO>
        <QTY>105</QTY>
        <QTYU>mg</QTYU>
      </CPTCMP>
      <CPTCMP>
        <LINE>1</LINE>
        <SUBNO>1</SUBNO>
        <QTY>500</QTY>
        <QTYU>mg</QTYU>
      </CPTCMP>
    </CPT>
    <PackGrSwissmedic>30</PackGrSwissmedic>
    <EinheitSwissmedic>Tablette(n)</EinheitSwissmedic>
    <SubstanceSwissmedic>ferrum(II), acidum ascorbicum</SubstanceSwissmedic>
    <CompositionSwissmedic>ferrum(II) 105 mg ut ferrosi sulfas dessiccatus, acidum ascorbicum 500 mg ut natrii ascorbas, color.: E 124, excipiens pro compresso obducto.</CompositionSwissmedic>
  </PRD>
  ...
  <RESULT_SWISS>
    <OK_ERROR_SWISS>OK</OK_ERROR_SWISS>
    <NBR_RECORD_SWISS>14336</NBR_RECORD_SWISS>
    <ERROR_CODE_SWISS/>
    <MESSAGE_SWISS/>
  </RESULT_SWISS>
</PRODUCT_SWISS>
```

### substance.xml

product.xml has relation to substance as `<SUBNO>`.

```
<?xml version="1.0" encoding="utf-8"?>
<SUBSTANCE xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://wiki.oddb.org/wiki.php?pagename=Swissmedic.Datendeklaration" CREATION_DATETIME="2012-12-11T14:27:17.4444763+0900" PROD_DATE="2012-12-11T14:27:17.4444763+0900" VALID_DATE="2012-12-11T14:27:17.4444763+0900">
  <SB DT="" SHA256="a510f9b1e7216cda2d5e0c3b82bacef96da963e14f36c97e0e1a8baf55d00287">
    <SUBNO>1</SUBNO>
    <NAML>Acidum ascorbicum (Vitamin C, E300)</NAML>
  </SB>
  <SB DT="" SHA256="de64fcc718b7f30bfe4283fb40c8b558cf2f30a8acc4a7bf6a643e82dfe82931">
    <SUBNO>2</SUBNO>
    <NAML>Alprostadilum</NAML>
  </SB>
  ...
  <RESULT>
    <OK_ERROR>OK</OK_ERROR>
    <NBR_RECORD>1441</NBR_RECORD>
    <ERROR_CODE/>
    <MESSAGE/>
  </RESULT>
</SUBSTANCE>
```

## Data sources

We use the following files:

* https://www.swissmedic.ch/de/therapeutic-products-lists-data/listen-und-verzeichnisse/verzeichnisse-humanarzneimittel.html (zugelassene Packungen and orphan drugs; the file links are read off this page, see below)
* https://raw.githubusercontent.com/zdavatz/oddb2xml_files/master/interactions_de_utf8.csv
* https://files.refdata.ch/simis-public-prod/Articles/1.0/Refdata.Articles.zip
* http://bag.e-mediat.net/SL2007.Web.External/File.axd?file=XMLPublications.zip
* https://www.medregbm.admin.ch/Publikation/CreateExcelListBetriebs
* https://www.medregbm.admin.ch/Publikation/CreateExcelListMedizinalPersons
* https://www.zurrose.ch/sites/default/files/media/downloads/medi/produktupdate/igm11/de/transfer.dat (ZurRose IGM11 Vollstamm; mirrored by `scripts/get_transfer.sh`, which the gem then reads via `http://pillbox.oddb.org/TRANSFER.ZIP` or a local seed. The former `zurrose.com/fileadmin/main/lib/download.php?file=…` path now redirects to the marketing homepage.)
* https://raw.githubusercontent.com/zdavatz/oddb2xml_files/master/NON-Pharma.xls
* http://download.swissmedicinfo.ch/ (AipsDownload)
* https://raw.githubusercontent.com/zdavatz/oddb2xml_files/master/LPPV.txt
* https://raw.githubusercontent.com/zdavatz/cpp2sqlite/master/input/atc_codes_multi_lingual.txt
* https://epl.bag.admin.ch/static/sl/publication/fhir/foph-sl-publication-latest-{de,fr,it}.ndjson (FHIR NDJSON, used with `--fhir`)
* https://id.gs1.ch/01/07612345000961 (GS1 Switzerland firstbase CSV — full barcode registry, used with `-b`/`--firstbase`)

**Italian galenic forms (3.0.40).** Ticino registrations write the galenic form
in Italian in the Swissmedic name. Italian tablet names such as "compresse",
"compresse rivestite con film" or "compressa effervescente" are mapped to the
German forms (Tabletten, Filmtabletten, Brausetabletten); before 3.0.40 the
word "compresse" was taken for the French "compresse", a swab (Tupfer).

**Firstbase GTINs with several providers (3.0.38).** When the GS1 firstbase CSV
lists a GTIN more than once, the last row wins; a German, French or Italian
description it leaves empty is filled from the earlier row.

**Swissmedic lists and their date (3.0.37).** Swissmedic moved to a new website
on 01.12.2026; the lists now hang off the page above and are linked by file name
(`zugelassene-packungen-ham_de_fr…xlsx`, `liste-orphandrug-internet_de_fr…xlsx`;
since mid-December again `Zugelassene_Packungen HAM_<date>…xlsx` and
`Liste_OrphanDrug_<date>…xlsx`, found through the link texts "Zugelassene
Packungen" and "Humanarzneimittel mit Status Orphan Drug").
On that day both lists were published dated 28.02.2026 although the old site had
served 31.10.2026. oddb2xml reads the "Stand / Etat au" date of every download
and warns on stderr when a list is more than 62 days old. Set
`ODDB2XML_LAST_GOOD_DIR` to a persistent directory to have it keep the newest
list it has seen there: a download dated earlier, a failed download or a
listing page without the link then falls back to the kept copy (with a warning)
instead of building from older data or failing.

## Indikationscode (BAG XXXXX.NN)

In `--fhir` mode, oddb2xml extracts the BAG **Indikationscode** for SL
price-model drugs and emits one repeated `<INDICATION_CODE>` child per
indication on each `<PRD>` in `oddb_product.xml`:

```xml
<PRD DT="...">
  <GTIN>7680123456789</GTIN>
  ...
  <INDICATION_CODE code="20403.01" cud_id="CYRAMZA.01">In Kombination mit Paclitaxel für die Behandlung ...</INDICATION_CODE>
  <INDICATION_CODE code="20403.02" cud_id="CYRAMZA.02">In Kombination mit FOLFIRI ...</INDICATION_CODE>
  <PackGrSwissmedic>...</PackGrSwissmedic>
</PRD>
```

Since 3.0.10 the code is read directly from the explicit
`indicationCode` extension carried on each limitation
(`RegulatedAuthorization.indication[].extension[regulatedAuthorization-limitation]`),
introduced in the BAG SL FHIR export ≥ v2.0.5 (e.g. `20403.01` /
`20403.02`). The BAG changelog states that the limitation code
(`ClinicalUseDefinition.id`) and the indication code are **independent**
fields, so the previous reconstruction from `FOPHDossierNumber` + the
`.NN` CUD-id suffix is no longer used (it is kept only as a fallback for
older feeds without the extension). `cud_id` still carries the
`limitationIndication` reference, and the element body carries the
human-readable indication text from the referenced
`ClinicalUseDefinition`'s `indication.diseaseSymptomProcedure.concept.text`.

The same data is also exposed in-memory on each item and package as
`item[:indication_codes]` (an array of `{code:, cud_id:, text:}`
hashes) for downstream consumers that build their own emitters.

Counted on the live FOPH feed (`foph-sl-publication-latest-de.ndjson`,
6'775 bundles): **539** products carry a total of **1'293** codes.

Per BAG Rundschreiben vom 19. Februar 2026, the Indikationscode must
be transmitted with every prescription and invoice for SL price-model
drugs from **2026-07-01**; from **2027-01-01** insurers may reject
invoices without it. See issue
[#113](https://github.com/zdavatz/oddb2xml/issues/113).

Since 3.0.26 the same codes are also carried per article in the
**Elexis Artikelstamm v6** output (`--artikelstamm`). Each SL
price-model `<ITEM>` gains an `<ARTSL>` block with one `<ARTLIM>` per
limitation:

```xml
<ITEM PHARMATYPE="P">
  <GTIN>7680543780251</GTIN>
  ...
  <PRODNO>58398</PRODNO>
  <ARTSL>
    <PM>true</PM>
    <ARTLIMS>
      <ARTLIM>
        <LIMCD>MABTHERA.01</LIMCD>   <!-- BAG limitation code -->
        <INDCD>17079.01</INDCD>       <!-- Indikationscode XXXXX.NN -->
        <VDAT>2023-05-01T00:00:00</VDAT>
      </ARTLIM>
      <ARTLIM>
        <LIMCD>MABTHERA.04</LIMCD>
        <INDCD>17079.03</INDCD>
        <VDAT>2026-05-01T00:00:00</VDAT>
        <VTDAT>2026-06-30T00:00:00</VTDAT>
      </ARTLIM>
    </ARTLIMS>
  </ARTSL>
</ITEM>
```

The output bumps from Artikelstamm v5 to **v6** (namespace
`http://elexis.ch/Elexis_Artikelstamm_v6`, file
`artikelstamm_DDMMYYYY_v6.xml`, validated against the bundled
`Elexis_Artikelstamm_v6.xsd`); consumers must switch to the v6 file.

Consumers that have not yet migrated can keep receiving the **legacy v5
file** by adding `--artikelstamm-v5` (implies `--artikelstamm`). This writes
`artikelstamm_DDMMYYYY_v5.xml`/`.csv` *in addition to* the v6 files, in the
older v5 format (namespace `http://elexis.ch/Elexis_Artikelstamm_v5`, no
`<ARTSL>` block, validated against the bundled `Elexis_Artikelstamm_v5.xsd`).
The download and data-preparation phase runs only once, so both versions are
produced from a single build.

Since 3.0.27 the same indication codes are also carried per article in
the `-e`/`--extended` and `-b`/`--firstbase` feeds: each SL price-model
`<ART>` in `oddb_article.xml` gets one `<INDICATION_CODE>` child per
indication — the flat shape already used on `<PRD>` in
`oddb_product.xml`, enriched with the limitation code and validity
dates:

```xml
<ART DT="...">
  ...
  <INDICATION_CODE code="17079.01" cud_id="MABTHERA.01"
      limcd="MABTHERA.01" vdat="2023-05-01T00:00:00"
      vtdat="">In Kombination ...</INDICATION_CODE>
</ART>
```

## Limitation texts in `--fhir` mode

In 3.0.8 we fixed empty `<DescriptionDe/Fr/It>` on every `<Limitation>`
in the FHIR-built output. The live BAG FHIR feed does **not** carry
limitation text inline on the `regulatedAuthorization-limitation`
extension. Instead the extension holds a `limitationIndication`
reference to a `ClinicalUseDefinition` whose
`indication.diseaseSymptomProcedure.concept.text` is the actual text:

```
RegulatedAuthorization/65839
  └─ indication.extension[limitation]
       ├─ status, statusDate, period, firstLimitationDate
       └─ limitationIndication → ClinicalUseDefinition/NORDIMET
                                  └─ concept.text = "Wird nicht ..."
```

The CUDs are identical in `id` across the three per-language NDJSON
files (`foph-sl-publication-latest-{de,fr,it}.ndjson`); only the
`concept.text` differs. `FhirExtractor` resolves DE from the primary
file and merges FR/IT in via the same CUD id. Coverage on the live
feed went from 0 / 9'108 to 9'108 / 9'108 (100 %). See issue
[#116](https://github.com/zdavatz/oddb2xml/issues/116).

## Refdata data-quality compensation

Refdata.Articles.xml from `files.refdata.ch` ships with a number of recurring
data-quality issues that propagate into downstream systems unchanged. oddb2xml
applies a small set of conservative cleanups before emitting any output. See
GitHub issue [#112](https://github.com/zdavatz/oddb2xml/issues/112) for the
full catalogue and the parallel report sent to Refdata.

Currently active fixes (`lib/oddb2xml/refdata_cleanup.rb`):

* **Doubled dose token** — Refdata sometimes emits the strength twice in
  `<FullName>`, e.g. `MIRTAZAPIN Sandoz eco 30 mg / 30 mg / 100 Tablette`.
  When the matching Swissmedic entry shows a single active substance, the
  duplicate token is collapsed to a single occurrence. Real combination
  products (e.g. PHESGO 600 mg / 600 mg / 10 ml — pertuzumab + trastuzumab)
  are detected via the comma in `substance_swissmedic` and left untouched.
* **German pack volume disagreeing with French and Italian** (3.0.36) — Refdata
  sometimes carries a wrong volume in the German name only, e.g.
  `PRIVIGEN 10% Inf Lös 200 ml Dfl` for the 400 ml pack (GTIN 7680583140053)
  while the French and Italian names say 400 ml. When the French and Italian
  names agree on a single standalone `<n> ml` and the German one differs, the
  German number is replaced. Concentrations such as `mg/ml` are ignored. On
  the September 2026 file this changes exactly four articles (PRIVIGEN 400 ml,
  FERINJECT, VIYANA and FERYXA 1000 mg 20 ml), all confirmed by ZurRose.
  The four records have been reported to Refdata; once corrected at the
  source the rule simply stops matching.
* **Season of flu vaccines** (3.0.41) — flu vaccines (ATC J07BB) get new
  pack codes every season, and until 2025/2026 Refdata named the season
  (`FLUARIX TETRA m sep Nad 2025/2026 0.5 ml`). The 2026/2027 registrations
  dropped it: `FLUARIX Inj Susp Fertspr 15 µg 10 Stk` (7680700420044), likewise
  INFLUVAC and EFLUELDA TIV; only VAXIGRIP kept it. When the German Refdata
  name has no season and the ZurRose name of the same GTIN carries exactly one
  (and starts with the same brand), the season is inserted after the word that
  precedes it at ZurRose, else after the brand:
  `FLUARIX Inj Susp 2026/2027 Fertspr 15 µg 10 Stk`. German name only. On the
  file of 28.12.2026 this changes seven articles (FLUARIX, INFLUVAC and
  EFLUELDA TIV 2026/2027, INFLUVAC Tetra 2025/26). Requested by Vitabyte,
  reported to Refdata.

The cleanup runs at the start of `prepare_articles` in `Builder` and is
idempotent. Each rule is guarded by a Swissmedic-side heuristic so genuine
data is never altered.

## Rules for matching GTIN (aka EAN13), product number and IKSNR

For drugs which appear in Packungen.xlsx file published by Swissmedic the following rule is used to create the GTIN
* First 4 digits identify SwissMedic and are fixed to 7680
* next 5 digits corresponding to IKSNR (authorization) number
* next 3 digits corresponding to Packungscode
* last digit is checksum

The product number is calculated as
* 5 digits corresponding to IKSNR (authorization) number
* 2 digits corresponding to Dosisstärke (aka sequence number)

In oddb_article.xml you find
* GTIN is found as "BC" inside "ARTBAR"
* The product number as field PRODNO

Example given. For the IKSNR 48305 sequence number 1 named "Felden, Gel" with Packungscode "024" we get GTIN 7680483050247 and a product number 483051.


## SSLv3 cert for Windows Users

Some websites need SSLv3 connection.
If you don't have these root CA files (x509), Please install these Certificates before running.  
see [cURL Website](http://curl.haxx.se/ca/)

You can confirm wit `ruby -ropenssl -e 'p OpenSSL::X509::DEFAULT_CERT_FILE'`.

### Windows User: Making your SSL Certificate permanent via your PATH

1. Download this [cacert.pem](http://curl.haxx.se/ca/cacert.pem) (cURL) into your HOME directory.
 * or directly select cacert.pem from your oddb2xml-x.x.x gems directory.
 * tools/cacert.pem is bundled with the oddb2xml gem.
2. Then Choose Menu "Control Panel" > "System" > "Advanced system settings"
 * This opens the "System Properties" Window.
3. Click "Advanced" Tab.
4. Click "Environment Variables" button.
5. Add set variable entry "SSL\_CERT\_FILE=%HOMEPATH%\cacert.pem"
  * Variable name: SSL\_CERT\_FILE
  * Variable value: %HOMEPATH%\cacert.pem
  * with "New..." button into upper are "User variables for xxx"
6. Do not remove this cacert.pem. All SSLv3 connections use this file.

### win_fetch_cacerts.rb
You can also run

* tools/win_fetch_cacerts.rb

for your currently open Terminal to download and set the Certificate.


## Troubleshooting downloads

oddb2xml runs a connectivity precheck and prints an `oddb2xml CONNECTIVITY
WARNING` listing any source host it cannot reach; set
`ODDB2XML_SKIP_PROXY_CHECK=1` to silence it.

A source host may finish the TLS handshake and then **reset the connection
before sending any HTTP response** (`Errno::ECONNRESET` / "Connection reset by
peer"; `wget` reports "Read error (Error in the pull function.) in headers").
When this happens for only one host while everything else is reachable, and a
normal browser still opens the site, it is usually an **anti-bot gateway (WAF)
that blocks by TLS fingerprint or source-IP reputation** rather than an outage
— a User-Agent change does not help. Mitigations: retry later from the same
host, run the download from a different egress IP, fetch the affected file with
a browser-grade client (a TLS-impersonating downloader or a headless browser)
into `downloads/` and continue with `--skip-download`, or ask the source to
allow-list the host.

The deployment driver `scripts/run_oddb2xml.sh` already retries the whole build
a few times on such transient failures (`ODDB2XML_RETRIES`,
`ODDB2XML_RETRY_DELAY`); a persistent per-host block still needs one of the
mitigations above.

## Deployment (the mediupdatexml.oddb.org download site)

The `scripts/` directory automates the public download site
<https://mediupdatexml.oddb.org>. These scripts are not part of the gem, but
they are the reference setup for running oddb2xml unattended.

* `get_transfer.sh` — mirrors the ZurRose IGM11 Vollstamm (`transfer.dat`) to
  `/home/zdavatz/software/get_transfer/TRANSFER.ZIP` (cron 00:30), which the
  nightly build seeds into its `downloads/` cache instead of fetching
  `pillbox.oddb.org` — that host is only a mirror of this same job. Validates
  the fixed-width record shape (98 bytes per record) before publishing, and
  keeps the previous zip when the download fails, so a ZurRose outage cannot
  abort the 01:00 build. Override the source with `TRANSFER_URL`.
* `run_oddb2xml.sh` — nightly driver (cron 01:00). Downloads the sources once,
  then builds the `-b` feed at price increments 45/50/55 plus `default` (no
  increment) and the Artikelstamm (v6 + legacy v5), retrying transient download
  failures (`ODDB2XML_RETRIES`, `ODDB2XML_RETRY_DELAY`).
* `swissmedic_watch.sh` — every 30 min. While Swissmedic blocks this host it is
  a silent no-op; the moment the site answers again it launches one build (at
  most once per day).
* `generate_index_html.sh` and `visitor_stats.py` — landing page with live
  article counts and a visitor graph, refreshed hourly.
* `setup_new_server.sh` — provisions a bare Debian host in one command:
  packages, user permissions, the build/output directories,
  `/etc/cron.d/mediupdatexml`, logrotate, then the Apache vhost and Let's
  Encrypt certificate via `setup_mediupdatexml_web.sh`. Run as root; idempotent.
* `setup_rust2xml.sh` — installs the Rust toolchain and builds
  [rust2xml](https://github.com/zdavatz/rust2xml) for the 03:00 Artikelstamm
  job. Run as the build user, not root.
* `setup_aips2sqlite.sh` — installs the Java runtime, restores the
  [aips2sqlite](https://github.com/zdavatz/aips2sqlite) checkout and creates
  `jars/output`, the target of the `/aips2sqlite/` Apache alias, plus the 04:30
  cron entry that regenerates the Fachinformationen. Run as root; idempotent.
  Without it every `/aips2sqlite/` link answers 403, because Apache denies a
  path that does not exist.
  The job's output is only as robust as its side files: when one of the
  `/aips2sqlite/` files goes stale or tiny, look at the timestamps and sizes in
  `jars/output/` first (a `amiko_db_full_idx_de.db` of a few kB means the
  `--lang=de` step died) and then at `generate_aips_fi.log` -- twice now an
  upstream file changed shape (Refdata articles without barcode, 08/2026;
  SwissDRG serving an HTML page for a retired xlsx id, 09/2026) and the Java
  side crashed instead of skipping. Both are fixed in aips2sqlite; the rule
  there is that a missing side file costs its data, never the run.
* `setup_rust2xml_web.sh` — the search page at
  [mediupdatexml.oddb.org/suche/](https://mediupdatexml.oddb.org/suche/):
  enables `mod_proxy`/`mod_proxy_http`, proxies `/suche/` to `rust2xml-web`
  on `127.0.0.1:3020` and adds an `@reboot` start to the cron file. Run as
  root; idempotent. The server and its database come from the
  [rust2xml](https://github.com/zdavatz/rust2xml) 03:00 job, which also
  publishes `artikelstamm/rust2xml/rust2xml.sqlite`. The landing page links
  the search only while it answers.
* `transfer.sh` — optional scp hand-off of the output tree to the HIN
  download server. **Obsolete, and deliberately not wired up**: `SCP_DEST` has
  no default and the script is not in `/etc/cron.d/mediupdatexml`. HIN links
  this site's URLs directly, so there is nothing left to copy; the unfed mirror
  it used to push to is
  [issue #127](https://github.com/zdavatz/oddb2xml/issues/127).

One Debian-specific pitfall worth knowing when running oddb2xml from cron: with
the system Ruby, `gem install oddb2xml` as an unprivileged user cannot write
`/var/lib/gems` and falls back to a user install under
`~/.local/share/gem/ruby/X.Y.0/bin`, which is on no default PATH — the build
then fails with `oddb2xml: command not found`. `run_oddb2xml.sh` and
`swissmedic_watch.sh` add that directory and `/usr/local/bin` to `PATH`
themselves.

## Testing

On a host where the system gem directory is not writable (the mediupdatexml.oddb.org
box, for instance), point bundler somewhere it may write, otherwise `bundle install`
aborts while installing `rake`:

```bash
BUNDLE_PATH=/tmp/oddb2xml-bundle bundle install
BUNDLE_PATH=/tmp/oddb2xml-bundle bundle exec rspec
```

* Calling rake spec runs spec tests.
* Calling rake test installs the gems and runs oddb2xml with the most commonly used combinations. All output is placed under under ausgabe/<timestamp>. These files should be manually compared to the ones generated by the last release to check for possible problems.
* we use the gem VCR to record real HTTP responses.
** Removing the directory fixtures and running @bundle exec rspec spec/downloader_spec.rb@ gets the actual content from the different servers
** To minimize the downloaded size we use several @before_record@ hooks to select the desired content, eg. only the 5 items from EPha.


## Releasing a new version

1. Bump `Oddb2xml::VERSION` in `lib/oddb2xml/version.rb` and the `oddb2xml (X.Y.Z)`
   line in `Gemfile.lock`.
2. Prepend an entry to `History.txt` (`=== X.Y.Z / DD.MM.YYYY`).
3. Commit, then tag and push:

   ```bash
   git tag -a vX.Y.Z -m "Version X.Y.Z"
   git push origin master && git push origin vX.Y.Z
   ```

   The tag triggers `.github/workflows/release.yml`, which builds the gem and
   publishes a GitHub release with the `.gem` attached. It does **not** push to
   rubygems.org — that step is manual. The workflow pins Ruby 3.3: with
   `ruby-version: ruby` it took the newest Ruby, and on 28.12.2026 that was
   4.1.0, under which Bundler aborts (`uninitialized constant
   Pathname::SEPARATOR_PAT`) and v3.0.41 got no release until it was created
   by hand (`gh release create vX.Y.Z oddb2xml-X.Y.Z.gem`).
4. Build and push the gem:

   ```bash
   gem build oddb2xml.gemspec
   gem push oddb2xml-X.Y.Z.gem --otp <code>
   ```

The push needs an API key in the file that `ruby -e 'require "rubygems"; puts
Gem.configuration.credentials_path'` reports — on Debian with the system Ruby
that is `~/.local/share/gem/credentials`, not the `~/.gem/credentials` most
documentation names. Create it with `gem signin`, or write it by hand as

```yaml
---
:rubygems_api_key: rubygems_...
```

and `chmod 600` it. Multi-factor authentication is enabled on this gem, so
`--otp` is required **in addition to** the API key; a missing key reports
`Invalid credentials / code: 401` rather than anything about the OTP, which is
easy to misread as an expired code.

Finally, update the download server, which runs the released gem rather than
this checkout:

```bash
sudo gem install oddb2xml
```
