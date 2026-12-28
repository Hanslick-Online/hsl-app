<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns="http://www.w3.org/1999/xhtml"
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    version="2.0" exclude-result-prefixes="xsl tei xs">

    <xsl:template name="searchable-line-break">
        <xsl:param name="toggleable" as="xs:boolean" select="true()"/>
        <xsl:choose>
            <xsl:when test="@break = 'no' or (self::tei:cb and following-sibling::node()[1]/self::tei:lb[@break = 'no'])">
                <span aria-hidden="true">
                    <xsl:attribute name="class" select="if ($toggleable) then 'pb word-line-break badge-item' else 'word-line-break'"/>
                </span>
            </xsl:when>
            <xsl:when test="$toggleable"><br class="pb badge-item"/></xsl:when>
            <xsl:otherwise><br/></xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="searchable-page-label">
        <span class="pb">
            <xsl:choose>
                <xsl:when test="@break = 'no'
                    or following-sibling::node()[1][self::tei:lb[@break = 'no'] or self::tei:cb[@break = 'no']]
                    or (following-sibling::node()[1]/self::tei:cb and following-sibling::node()[2]/self::tei:lb[@break = 'no'])">
                    <xsl:attribute name="data-page-label" select="@n"/>
                    <xsl:attribute name="aria-label" select="@n"/>
                </xsl:when>
                <xsl:otherwise><xsl:value-of select="@n"/></xsl:otherwise>
            </xsl:choose>
        </span>
    </xsl:template>
</xsl:stylesheet>
