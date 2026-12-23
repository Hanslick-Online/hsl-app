<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:hsl="https://hanslick.acdh.oeaw.ac.at/ns/hsl" exclude-result-prefixes="xs xsl tei hsl" version="2.0">
    <xsl:import href="./i18n-utils.xsl"/>
    <xsl:import href="./display-dates.xsl"/>

    <xsl:output encoding="UTF-8" media-type="text/html" method="xhtml" version="1.0" indent="yes" omit-xml-declaration="yes"/>

    <doc xmlns="http://www.oxygenxml.com/ns/doc/xsl">
        <desc>
            <h1>Widget entities modal.</h1>
            <p>Contact person: daniel.elsner@oeaw.ac.at</p>
            <p>Applied with call-templates in html:body.</p>
            <p>Custom template to create modal templates for each entity.</p>
        </desc>
    </doc>

    <xsl:template name="entities-modal">
        <xsl:for-each select=".//tei:listPerson/tei:person">
            <xsl:variable name="norm-name">
                <xsl:value-of select="
                        if (./tei:persName[@type = 'main']/tei:forename/text() and ./tei:persName[@type = 'main']/tei:surname/text())
                        then
                        (concat(./tei:persName[@type = 'main']/tei:surname, ', ', ./tei:persName[@type = 'main']/tei:forename))
                        else
                            (./tei:persName[@type = 'main'])
                        "/>
            </xsl:variable>
            <div class="modal fade" id="{@xml:id}" data-bs-toggle="modal" tabindex="-1" aria-labelledby="{$norm-name}" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <div class="modal-header">
                            <div>
                                <h1 class="modal-title fs-5" id="staticBackdropLabel">
                                    <xsl:value-of select="$norm-name"/>

                                    <xsl:if test="@role='fictional'">
                                        <xsl:call-template name="localized-text">
                                            <xsl:with-param name="de" select="' (Figur)'"/>
                                            <xsl:with-param name="en" select="' (character)'"/>
                                        </xsl:call-template>
                                    </xsl:if>
                                </h1>
                                <xsl:if test="./tei:persName[@type='alternative']/tei:surname/text() or ./tei:persName[@type = 'alternative']/tei:surname/text()">
                                    <h2 class="modal-title fs-6">
                                        <xsl:if test="./tei:persName[@type = 'alternative']/tei:surname/text()">
                                            <xsl:value-of select="./tei:persName[@type = 'alternative']/tei:surname" />
                                        </xsl:if>
                                        <xsl:if test="./tei:persName[@type = 'alternative']/tei:surname/text() and ./tei:persName[@type = 'alternative']/tei:forename/text()">
                                            <xsl:text>, </xsl:text>
                                        </xsl:if>
                                        <xsl:if test="./tei:persName[@type = 'alternative']/tei:forename/text()">
                                            <xsl:value-of select="./tei:persName[@type = 'alternative']/tei:forename" />
                                            <xsl:text> (alt.)</xsl:text>
                                        </xsl:if>
                                    </h2>
                                </xsl:if>
                            </div>
                            <button type="button" class="btn-close" data-bs-dismiss="modal">
                                <span class="visually-hidden">
                                    <xsl:call-template name="localized-text">
                                        <xsl:with-param name="de" select="'Schließen'"/>
                                        <xsl:with-param name="en" select="'Close'"/>
                                    </xsl:call-template>
                                </span>
                            </button>
                        </div>
                        <div class="modal-body">
                            <table>
                                <tbody>
                                    <xsl:variable name="geburtsdatum" select="normalize-space(./tei:birth)"/>
                                    <xsl:variable name="todesdatum" select="normalize-space(./tei:death)"/>
                                    <xsl:variable name="lebensdatum" select="normalize-space(./tei:note[@type='lifespan'])"/>
                                    <xsl:variable name="characterof" select="./tei:listBibl[@type = 'characterOf']"/>
                                    <xsl:variable name="createdby" select="document('../../data/indices/listbibl.xml')//tei:bibl[@xml:id = $characterof/tei:bibl/@n]/tei:author/tei:persName"/>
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
                                                        <xsl:if test="position() lt 4">
                                                            <li>
                                                                <xsl:value-of select="./text()"/>
                                                            </li>
                                                        </xsl:if>
                                                    </xsl:for-each>
                                                </ul>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="$characterof">
                                        <tr>
                                            <th>
                                                <xsl:call-template name="localized-text">
                                                    <xsl:with-param name="de" select="if (count($characterof) = 1) then 'Werk' else 'Werke'"/>
                                                    <xsl:with-param name="en" select="if (count($characterof) = 1) then 'Work' else 'Works'"/>
                                                </xsl:call-template>
                                            </th>
                                            <td>
                                                <ul>
                                                    <xsl:for-each select="$characterof">
                                                        <li>
                                                            <span class="work-title"><xsl:value-of select="."/></span>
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
                                                        <li>
                                                            <xsl:value-of select="."/>
                                                        </li>
                                                    </xsl:for-each>
                                                </ul>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='GND']/text()">
                                        <tr>
                                            <th>GND</th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='GND']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype = 'GND'], '/')[last()]"/>
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                                        <tr>
                                            <th>WIKIDATA</th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='WIKIDATA']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='PMB']/text()">
                                        <tr>
                                            <th>PMB</th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='PMB']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype='PMB'], '/')[last()]"/>
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='OEBL']/text()">
                                        <tr>
                                            <th>OEBL</th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='OEBL']}" target="_blank">
                                                    <xsl:value-of select="concat( tokenize(./tei:idno[@subtype='OEBL'], '/')[last() - 1],
                                                        '/', replace(tokenize(./tei:idno[@subtype='OEBL'], '/')[last()], '.xml', '')
                                                        )"/>
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='OEML']/text()">
                                        <tr>
                                            <th>OEML</th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='OEML']}" target="_blank">
                                                    <xsl:value-of select="concat( tokenize(./tei:idno[@subtype='OEML'], '/')[last() - 1],
                                                        '/', replace(tokenize(./tei:idno[@subtype='OEML'], '/')[last()], '.xml', '')
                                                        )"/>
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="@cert">
                                        <tr>
                                            <th>
                                                <xsl:call-template name="localized-text">
                                                    <xsl:with-param name="de" select="'Überprüft'"/>
                                                    <xsl:with-param name="en" select="'Verified'"/>
                                                </xsl:call-template>
                                            </th>
                                            <td>
                                                <xsl:choose>
                                                    <xsl:when test="@cert='high'">
                                                        mehrfach
                                                    </xsl:when>
                                                    <xsl:otherwise>
                                                        einmalig
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <tr>
                                        <th/>
                                        <td style="padding-top: 1em;">
                                            <a href="{concat(@xml:id, '.html')}">
                                                <xsl:call-template name="localized-text">
                                                    <xsl:with-param name="de" select="'Weitere Details'"/>
                                                    <xsl:with-param name="en" select="'Further details'"/>
                                                </xsl:call-template>
                                            </a>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                <xsl:call-template name="localized-text">
                                    <xsl:with-param name="de" select="'Schließen'"/>
                                    <xsl:with-param name="en" select="'Close'"/>
                                </xsl:call-template>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </xsl:for-each>
        <xsl:for-each select=".//tei:listPlace/tei:place">
            <div class="modal fade" id="{@xml:id}" data-bs-toggle="modal" tabindex="-1" aria-labelledby="{if(./tei:settlement) then(./tei:settlement/tei:placeName[@type='main']) else (./tei:placeName[@type='main'])}" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h1 class="modal-title fs-5" id="staticBackdropLabel">
                                <xsl:value-of select="
                                        if (./tei:settlement) then
                                            (./tei:settlement/tei:placeName[@type = 'main'])
                                        else
                                            (./tei:placeName[@type = 'main'])" />
                            </h1>
                            <button type="button" class="btn-close" data-bs-dismiss="modal">
                                <span class="visually-hidden">
                                    <xsl:call-template name="localized-text">
                                        <xsl:with-param name="de" select="'Schließen'"/>
                                        <xsl:with-param name="en" select="'Close'"/>
                                    </xsl:call-template>
                                </span>
                            </button>
                        </div>
                        <div class="modal-body">
                            <table>
                                <tbody>
                                    <xsl:if test=".//tei:placeName[@type='alternative']/text()">
                                        <tr>
                                            <th> Alternativname </th>
                                            <td>
                                                <xsl:value-of select="
                                                    if (./tei:settlement) then
                                                    (./tei:settlement/tei:placeName[@type = 'alternative'])
                                                    else
                                                    (./tei:placeName[@type = 'alternative'])" />
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:country/text()">
                                        <tr>
                                            <th> Land </th>
                                            <td>
                                                <xsl:value-of select="./tei:country"/>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:settlement/@type">
                                        <tr>
                                            <th> Typ </th>
                                            <td>
                                                <xsl:value-of select="concat(./tei:settlement/@type, ', ', ./tei:desc[@type='entity_type'])"/>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='GEONAMES']/text()">
                                        <tr>
                                            <th> Geonames </th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='GEONAMES']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype = 'GEONAMES'], '/')[4]" />
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='GND']/text()">
                                        <tr>
                                            <th> GND </th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='GND']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype = 'GND'], '/')[last()]" />
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                                        <tr>
                                            <th> WIKIDATA </th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='WIKIDATA']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype = 'WIKIDATA'], '/')[last()]" />
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="@cert">
                                        <tr>
                                            <th>
                                                Überprüft
                                            </th>
                                            <td>
                                                <xsl:choose>
                                                    <xsl:when test="@cert='high'">
                                                        mehrfach
                                                    </xsl:when>
                                                    <xsl:otherwise>
                                                        einmalig
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <tr>
                                        <th></th>
                                        <td style="padding-top: 1em;">
                                            <a href="{concat(@xml:id, '.html')}"> Weitere Details </a>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                <xsl:call-template name="localized-text">
                                    <xsl:with-param name="de" select="'Schließen'"/>
                                    <xsl:with-param name="en" select="'Close'"/>
                                </xsl:call-template>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </xsl:for-each>
        <xsl:for-each select=".//tei:listBibl/tei:bibl">
            <div class="modal fade" id="{@xml:id}" data-bs-toggle="modal" tabindex="-1" aria-labelledby="{./tei:title[@type='main']}" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <div class="modal-header">
                            <div>
                                <h1 class="modal-title fs-5" id="staticBackdropLabel">
                                    <xsl:value-of select="./tei:title[@type = 'main']"/>
                                </h1 >
                                <xsl:if test="./tei:title[@type = 'alternative']/text()">
                                    <h2 class="modal-title fs-6">
                                        <xsl:value-of select="concat(./tei:title[@type = 'alternative'], ' (alt.)')"/>
                                    </h2>
                                </xsl:if>
                            </div>
                            <button type="button" class="btn-close" data-bs-dismiss="modal">
                                <span class="visually-hidden">
                                    <xsl:call-template name="localized-text">
                                        <xsl:with-param name="de" select="'Schließen'"/>
                                        <xsl:with-param name="en" select="'Close'"/>
                                    </xsl:call-template>
                                </span>
                            </button>
                        </div>
                        <div class="modal-body">
                            <table>
                                <tbody>
                                    <xsl:if test="./tei:author">
                                        <tr>
                                            <th> Autor(en) </th>
                                            <td>
                                                <ul>
                                                    <xsl:for-each select="./tei:author">
                                                        <xsl:sort select="./tei:persName" order="ascending"/>
                                                        <li>
                                                            <a href="{replace(@ref, '#', '')}.html">
                                                                <xsl:value-of select="./tei:persName"/>
                                                            </a>
                                                        </li>
                                                    </xsl:for-each>
                                                </ul>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='GND']/text()">
                                        <tr>
                                            <th> GND ID </th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='GND']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype = 'GND'], '/')[last()]" />
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                                        <tr>
                                            <th> WIKIDATA </th>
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
                                                            Personen der Moderne Basis (PMB)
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
                                                            Österreichisches Musiklexikon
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
                                                            Österreichisches Biographisches Lexikon
                                            </th>
                                            <td>
                                                <a href="{./tei:idno[@subtype='OEBL']}" target="_blank">
                                                    <xsl:value-of select="tokenize(./tei:idno[@subtype='OEBL'], '/')[last()]"/>
                                                </a>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="./tei:noteGrp[@type='Werkbezug']">
                                        <tr>
                                            <th> Werkbezug </th>
                                            <td>
                                                <ul>
                                                    <xsl:for-each select="./tei:noteGrp[@type='Werkbezug']/tei:note">
                                                        <li>
                                                            <a href="{@target}">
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
                                            <th> Digitalisat </th>
                                            <td>vorhanden
                                                                                                                                                                                                                                                                                                                                                                                                                                                                        <!--<ul>
                                                    <xsl:for-each select="./tei:idno[@subtype = 'Digitalisat']">
                                                        <li>
                                                            <a href="{./text()}" target="_blank">
                                                                <xsl:value-of select="./text()" />
                                                            </a>
                                                        </li>
                                                    </xsl:for-each>
                                                </ul>-->
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <xsl:if test="@cert">
                                        <tr>
                                            <th>
                                                Überprüft
                                            </th>
                                            <td>
                                                <xsl:choose>
                                                    <xsl:when test="@cert='high'">
                                                        mehrfach
                                                    </xsl:when>
                                                    <xsl:otherwise>
                                                        einmalig
                                                    </xsl:otherwise>
                                                </xsl:choose>
                                            </td>
                                        </tr>
                                    </xsl:if>
                                    <tr>
                                        <th></th>
                                        <td style="padding-top: 1em;">
                                            <a href="{concat(@xml:id, '.html')}"> Weitere Details </a>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                                <xsl:call-template name="localized-text">
                                    <xsl:with-param name="de" select="'Schließen'"/>
                                    <xsl:with-param name="en" select="'Close'"/>
                                </xsl:call-template>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </xsl:for-each>
    </xsl:template>
</xsl:stylesheet>
