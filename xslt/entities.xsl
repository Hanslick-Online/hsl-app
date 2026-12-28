<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:hsl="https://hanslick.acdh.oeaw.ac.at/ns/hsl" version="2.0" exclude-result-prefixes="xsl tei xs hsl">
    <xsl:import href="./partials/i18n-utils.xsl"/>
    <xsl:import href="./partials/display-dates.xsl"/>
    <xsl:import href="./partials/html_navbar_i18n.xsl"/>
    <xsl:import href="./partials/html_head.xsl"/>
    <xsl:import href="partials/html_footer_i18n.xsl"/>

    <xsl:output encoding="UTF-8" media-type="text/html" method="xhtml" version="1.0" indent="no" omit-xml-declaration="yes"/>

    <xsl:function name="hsl:target-to-html" as="xs:string">
        <xsl:param name="target" as="xs:string"/>
        <xsl:sequence select="
            if (matches($target, '^t__\d\d_VMS_\d\d\d\d_.*\.xml$'))
            then replace($target, '^t__(\d\d)_VMS_(\d\d\d\d)_.*\.xml$', 't__VMS_Auflage_$1_$2.html')
            else replace($target, '\.xml$', '.html')
        "/>
    </xsl:function>

    <xsl:template match="/">
        <xsl:variable name="doc_title">
            <xsl:value-of select=".//tei:titleStmt//tei:title[@type='main'][1]/text()"/>
        </xsl:variable>
        <xsl:choose>
            <xsl:when test="contains($doc_title, 'Personenregister')">
                <xsl:for-each select="//tei:person">
                    <xsl:variable name="doc_url" select="concat(@xml:id, '.html')"/>
                    <xsl:result-document href="{$doc_url}">
                        <xsl:text disable-output-escaping='yes'>&lt;!DOCTYPE html&gt;</xsl:text>
                        <html lang="de" data-has-english="true" data-title-de="{$doc_title}" data-title-en="Person entry | Hanslick Edition">
                            <head>
                                <xsl:call-template name="html_head">
                                    <xsl:with-param name="html_title" select="$doc_title"></xsl:with-param>
                                </xsl:call-template>
                            </head>
                            <body class="page">
                                <div class="hfeed site" id="page">
                                    <xsl:call-template name="nav_bar_i18n"/>

                                    <div class="container-fluid">

                                        <table class="table entity-table">
                                            <tbody>
                                                <xsl:if test="./tei:persName[@type='main']/tei:surname/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Name'"/>
                                                                <xsl:with-param name="en" select="'Name'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:persName[@type='main']/tei:surname"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:persName[@type='main']/tei:forename/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Vorname'"/>
                                                                <xsl:with-param name="en" select="'Given name'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:persName[@type='main']/tei:forename"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:persName[@type='alternative']/tei:surname/text() or
                                                    . /tei:persName[@type='alternative']/tei:forename/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Name (alt)'"/>
                                                                <xsl:with-param name="en" select="'Alternative name'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:if test="./tei:persName[@type='alternative']/tei:surname/text()">
                                                                <xsl:value-of select="./tei:persName[@type='alternative']/tei:surname"/>
                                                            </xsl:if>
                                                            <xsl:if test="./tei:persName[@type='alternative']/tei:surname/text() and ./tei:persName[@type='alternative']/tei:forename/text()">
                                                                <xsl:text>, </xsl:text>
                                                            </xsl:if>
                                                            <xsl:if test="./tei:persName[@type='alternative']/tei:forename/text()">
                                                                <xsl:value-of select="./tei:persName[@type='alternative']/tei:forename"/>
                                                            </xsl:if>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="@role='fictional'">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Funktion'"/>
                                                                <xsl:with-param name="en" select="'Role'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <span data-lang="de">Figur</span>
                                                            <span data-lang="en" hidden="hidden">Character</span>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:variable name="authorof" select="./tei:listBibl[@type='authorOf']/tei:bibl"/>
                                                <xsl:variable name="characterof" select="./tei:listBibl[@type='characterOf']/tei:bibl"/>
                                                <xsl:variable name="createdby" select="document('../data/indices/listbibl.xml')//tei:bibl[@xml:id = $characterof/@n]/tei:author/tei:persName"/>
                                                <xsl:variable name="geburtsdatum" select="normalize-space(./tei:birth)"/>
                                                <xsl:variable name="todesdatum" select="normalize-space(./tei:death)"/>
                                                <xsl:variable name="lebensdatum" select="normalize-space(./tei:note[@type='lifespan'])"/>
                                                <xsl:if test="$geburtsdatum or $todesdatum or $lebensdatum">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Lebensdaten'"/>
                                                                <xsl:with-param name="en" select="'Life dates'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:choose>
                                                                <xsl:when test="$geburtsdatum and $todesdatum and $geburtsdatum != $todesdatum">
                                                                    <xsl:value-of select="hsl:display-dates($geburtsdatum)"/>
                                                                    <xsl:text>–</xsl:text>
                                                                    <xsl:value-of select="hsl:display-dates($todesdatum)"/>
                                                                </xsl:when>
                                                                <xsl:when test="$lebensdatum">
                                                                    <xsl:value-of select="hsl:display-dates($lebensdatum)"/>
                                                                </xsl:when>
                                                                <xsl:when test="$geburtsdatum">
                                                                    <xsl:value-of select="hsl:display-dates($geburtsdatum)"/>
                                                                </xsl:when>
                                                                <xsl:otherwise>
                                                                    <xsl:value-of select="hsl:display-dates($todesdatum)"/>
                                                                </xsl:otherwise>
                                                            </xsl:choose>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:occupation/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Beschreibung'"/>
                                                                <xsl:with-param name="en" select="'Description'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:occupation">
                                                                    <li>
                                                                        <xsl:value-of select="./text()"/>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='GND']/text()">
                                                    <tr>
                                                        <th>
                                                        GND
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='GND']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                                                    <tr>
                                                        <th>
                                                        Wikidata
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='WIKIDATA']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='PMB']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Personen der Moderne Basis (PMB)'"/>
                                                                <xsl:with-param name="en" select="'Persons of Modernity Base (PMB)'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='PMB']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='PMB'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='OEML']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Oesterreichisches Musiklexikon'"/>
                                                                <xsl:with-param name="en" select="'Austrian Music Lexicon'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='OEML']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='OEML'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='OEBL']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Oesterreichisches Biographisches Lexikon'"/>
                                                                <xsl:with-param name="en" select="'Austrian Biographical Lexicon'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='OEBL']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='OEBL'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="$authorof">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="if (count($authorof) = 1) then 'Werk (Schoepfer)' else 'Werke (Schoepfer)'"/>
                                                                <xsl:with-param name="en" select="if (count($authorof) = 1) then 'Work (creator)' else 'Works (creator)'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="$authorof">
                                                                    <xsl:sort select="." data-type="text"/>
                                                                    <li>
                                                                        <a href="{concat(@n, '.html')}">
                                                                            <xsl:value-of select="."/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="$characterof">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="if (count($characterof) = 1) then 'Werk (Figur)' else 'Werke (Figur)'"/>
                                                                <xsl:with-param name="en" select="if (count($characterof) = 1) then 'Work (character)' else 'Works (character)'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="$characterof">
                                                                    <xsl:sort select="." data-type="text"/>
                                                                    <li>
                                                                        <a href="{concat(@n, '.html')}" class="work-title">
                                                                            <xsl:value-of select="."/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="$createdby">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="if (count($createdby) = 1) then 'Autor' else 'Autoren'"/>
                                                                <xsl:with-param name="en" select="if (count($createdby) = 1) then 'Author' else 'Authors'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="$createdby">
                                                                    <xsl:sort select="." data-type="text"/>
                                                                    <li>
                                                                        <a href="{concat(substring-after(../@ref, '#'), '.html')}">
                                                                            <xsl:value-of select="."/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:noteGrp">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Erwähnt in'"/>
                                                                <xsl:with-param name="en" select="'Mentioned in'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:noteGrp/tei:note">
                                                                    <li>
                                                                        <a href="{concat(hsl:target-to-html(string(@target)), '?entity=', ../../@xml:id)}">
                                                                            <xsl:value-of select="./text()"/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="@cert">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Ueberprueft'"/>
                                                                <xsl:with-param name="en" select="'Verified'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:choose>
                                                                <xsl:when test="@cert='high'">
                                                                    <span data-lang="de">mehrfach</span>
                                                                    <span data-lang="en" hidden="hidden">multiple checks</span>
                                                                </xsl:when>
                                                                <xsl:otherwise>
                                                                    <span data-lang="de">einmalig</span>
                                                                    <span data-lang="en" hidden="hidden">single check</span>
                                                                </xsl:otherwise>
                                                            </xsl:choose>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                            </tbody>
                                        </table>

                                    </div>                                    <!-- .container-fluid -->
                                    <xsl:call-template name="html_footer_i18n"/>
                                </div>                                <!-- .site -->
                            </body>
                        </html>
                    </xsl:result-document>
                </xsl:for-each>
            </xsl:when>
            <xsl:when test="contains($doc_title, 'Ortsregister')">
                <xsl:for-each select="//tei:place">
                    <xsl:variable name="doc_url" select="concat(@xml:id, '.html')"/>
                    <xsl:result-document href="{$doc_url}">
                        <xsl:text disable-output-escaping='yes'>&lt;!DOCTYPE html&gt;</xsl:text>
                        <html lang="de" data-has-english="true" data-title-de="{$doc_title}" data-title-en="Place entry | Hanslick Edition">
                            <head>
                                <xsl:call-template name="html_head">
                                    <xsl:with-param name="html_title" select="$doc_title"></xsl:with-param>
                                </xsl:call-template>
                            </head>
                            <body class="page">
                                <div class="hfeed site" id="page">
                                    <xsl:call-template name="nav_bar_i18n"/>

                                    <div class="container-fluid">


                                        <table class="table entity-table">
                                            <tbody>
                                                <tr>
                                                    <th>
                                                        <xsl:call-template name="localized-text">
                                                            <xsl:with-param name="de" select="'Ortsname'"/>
                                                            <xsl:with-param name="en" select="'Place name'"/>
                                                        </xsl:call-template>
                                                    </th>
                                                    <td>
                                                        <xsl:choose>
                                                            <xsl:when test="./tei:settlement/tei:placeName[@type='main']">
                                                                <xsl:value-of select="./tei:settlement/tei:placeName[@type='main']"/>
                                                            </xsl:when>
                                                            <xsl:otherwise>
                                                                <xsl:value-of select="./tei:placeName[@type='main']"/>
                                                            </xsl:otherwise>
                                                        </xsl:choose>
                                                    </td>
                                                </tr>
                                                <xsl:if test="//tei:placeName[@type='alternative']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Ortsname (alt)'"/>
                                                                <xsl:with-param name="en" select="'Alternative place name'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:choose>
                                                                <xsl:when test="./tei:settlement/tei:placeName[@type='alternative']">
                                                                    <xsl:value-of select="./tei:settlement/tei:placeName[@type='alternative']"/>
                                                                </xsl:when>
                                                                <xsl:otherwise>
                                                                    <xsl:value-of select="./tei:placeName[@type='alternative']"/>
                                                                </xsl:otherwise>
                                                            </xsl:choose>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:location[@type='located_in_place']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Teil von'"/>
                                                                <xsl:with-param name="en" select="'Part of'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:location[@type='located_in_place']">

                                                                    <li>
                                                                        <a href="{./tei:placeName/@key}.html">
                                                                            <xsl:value-of select="./tei:placeName"/>
                                                                        </a>
                                                                    </li>

                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:country/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Land'"/>
                                                                <xsl:with-param name="en" select="'Country'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:country"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:settlement/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Typ'"/>
                                                                <xsl:with-param name="en" select="'Type'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:settlement/@type"/>
,                                                            <xsl:value-of select="./tei:desc[@type='entity_type']"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='GEONAMES']/text()">
                                                    <tr>
                                                        <th>
                                                        Geonames ID
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='GEONAMES']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='GEONAMES'], '/')[4]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='GND']/text()">
                                                    <tr>
                                                        <th>
                                                        GND ID
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='GND']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                                                    <tr>
                                                        <th>
                                                        Wikidata ID
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='WIKIDATA']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:location/tei:geo/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Latitude'"/>
                                                                <xsl:with-param name="en" select="'Latitude'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="tokenize(./tei:location/tei:geo, ', ')[1]"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:location/tei:geo/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Longitude'"/>
                                                                <xsl:with-param name="en" select="'Longitude'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="tokenize(./tei:location/tei:geo, ', ')[2]"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:noteGrp">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Erwähnt in'"/>
                                                                <xsl:with-param name="en" select="'Mentioned in'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:noteGrp/tei:note">
                                                                    <li>
                                                                        <a href="{concat(hsl:target-to-html(string(@target)), '?entity=', ../../@xml:id)}">
                                                                            <xsl:value-of select="./text()"/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="@cert">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Ueberprueft'"/>
                                                                <xsl:with-param name="en" select="'Verified'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:choose>
                                                                <xsl:when test="@cert='high'">
                                                                    <span data-lang="de">mehrfach</span>
                                                                    <span data-lang="en" hidden="hidden">multiple checks</span>
                                                                </xsl:when>
                                                                <xsl:otherwise>
                                                                    <span data-lang="de">einmalig</span>
                                                                    <span data-lang="en" hidden="hidden">single check</span>
                                                                </xsl:otherwise>
                                                            </xsl:choose>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                            </tbody>
                                        </table>

                                    </div>                                    <!-- .container-fluid -->
                                    <xsl:call-template name="html_footer_i18n"/>
                                </div>                                <!-- .site -->
                            </body>
                        </html>
                    </xsl:result-document>
                </xsl:for-each>
            </xsl:when>
            <xsl:when test="contains($doc_title, 'Werkregister')">
                <xsl:for-each select="//tei:bibl">
                    <xsl:variable name="doc_url" select="concat(@xml:id, '.html')"/>
                    <xsl:result-document href="{$doc_url}">
                        <xsl:text disable-output-escaping='yes'>&lt;!DOCTYPE html&gt;</xsl:text>
                        <html lang="de" data-has-english="true" data-title-de="{$doc_title}" data-title-en="Work entry | Hanslick Edition">
                            <head>
                                <xsl:call-template name="html_head">
                                    <xsl:with-param name="html_title" select="$doc_title"></xsl:with-param>
                                </xsl:call-template>
                            </head>
                            <body class="page">
                                <div class="hfeed site" id="page">
                                    <xsl:call-template name="nav_bar_i18n"/>

                                    <div class="container-fluid">

                                        <table class="table entity-table">
                                            <tbody>
                                                <xsl:if test="./tei:title[@type='main']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Titel'"/>
                                                                <xsl:with-param name="en" select="'Title'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:title[@type='main']"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:title[@type='alternative']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Titel (alt)'"/>
                                                                <xsl:with-param name="en" select="'Alternative title'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:title[@type='alternative']"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:author">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Autor(en)'"/>
                                                                <xsl:with-param name="en" select="'Author(s)'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:author">
                                                                    <xsl:sort select="./tei:persName" data-type="text" order="ascending"/>
                                                                    <li>
                                                                        <a href="{substring-after(@ref, '#')}.html">
                                                                            <xsl:value-of select="./tei:persName"/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:name[@type='character']">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Figur(en)'"/>
                                                                <xsl:with-param name="en" select="'Character(s)'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:name[@type='character']">
                                                                    <xsl:sort select="." data-type="text" order="ascending"/>
                                                                    <li>
                                                                        <a href="{substring-after(@ref, '#')}.html">
                                                                            <xsl:value-of select="."/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:date/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Datum'"/>
                                                                <xsl:with-param name="en" select="'Date'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:date"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:biblScope[@type='volume']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Band'"/>
                                                                <xsl:with-param name="en" select="'Volume'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:biblScope[@type='volume']"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:biblScope[@type='chapter']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Kapitel'"/>
                                                                <xsl:with-param name="en" select="'Chapter'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:biblScope[@type='chapter']"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='GND']/text()">
                                                    <tr>
                                                        <th>
                                                            GND
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@subtype='GND']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='WIKIDATA']">
                                                    <tr>
                                                        <th>
                                                            Wikidata
                                                        </th>
                                                        <td>
                                                            <a href="{./tei:idno[@type='WIKIDATA']}" target="_blank">
                                                                <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                                                            </a>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:noteGrp[@type='Werkbezug']">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Werkbezug'"/>
                                                                <xsl:with-param name="en" select="'Work relation'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:noteGrp[@type='Werkbezug']/tei:note">
                                                                    <li>
                                                                        <a href="{@target}.html">
                                                                            <xsl:value-of select="./text()" />
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:idno[@subtype='Digitalisat']/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Digitalisat'"/>
                                                                <xsl:with-param name="en" select="'Digital copy'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:idno[@subtype = 'Digitalisat']">
                                                                    <li>
                                                                        <a href="{./text()}" target="_blank">
                                                                            <xsl:value-of select="./text()" />
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:lang/text()">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Sprache'"/>
                                                                <xsl:with-param name="en" select="'Language'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:value-of select="./tei:lang"/>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="./tei:noteGrp">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Erwähnt in'"/>
                                                                <xsl:with-param name="en" select="'Mentioned in'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <ul>
                                                                <xsl:for-each select="./tei:noteGrp/tei:note[@type='mentions']">
                                                                    <li>
                                                                        <a href="{concat(hsl:target-to-html(string(@target)), '?entity=', ../../@xml:id)}">
                                                                            <xsl:value-of select="./text()"/>
                                                                        </a>
                                                                    </li>
                                                                </xsl:for-each>
                                                            </ul>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                                <xsl:if test="@cert">
                                                    <tr>
                                                        <th>
                                                            <xsl:call-template name="localized-text">
                                                                <xsl:with-param name="de" select="'Ueberprueft'"/>
                                                                <xsl:with-param name="en" select="'Verified'"/>
                                                            </xsl:call-template>
                                                        </th>
                                                        <td>
                                                            <xsl:choose>
                                                                <xsl:when test="@cert='high'">
                                                                    <span data-lang="de">mehrfach</span>
                                                                    <span data-lang="en" hidden="hidden">multiple checks</span>
                                                                </xsl:when>
                                                                <xsl:otherwise>
                                                                    <span data-lang="de">einmalig</span>
                                                                    <span data-lang="en" hidden="hidden">single check</span>
                                                                </xsl:otherwise>
                                                            </xsl:choose>
                                                        </td>
                                                    </tr>
                                                </xsl:if>
                                            </tbody>
                                        </table>

                                    </div>                                    <!-- .container-fluid -->
                                    <xsl:call-template name="html_footer_i18n"/>
                                </div>                                <!-- .site -->
                            </body>
                        </html>
                    </xsl:result-document>
                </xsl:for-each>
            </xsl:when>

        </xsl:choose>
    </xsl:template>

</xsl:stylesheet>
