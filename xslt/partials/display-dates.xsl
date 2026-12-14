<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:hsl="https://hanslick.acdh.oeaw.ac.at/ns/hsl"
    version="2.0" exclude-result-prefixes="xs hsl">

    <xsl:function name="hsl:display-dates" as="xs:string">
        <xsl:param name="value" as="xs:string"/>
        <xsl:sequence select="replace($value, '(\d{4})-(\d{2})-(\d{2})', '$3.$2.$1')"/>
    </xsl:function>
</xsl:stylesheet>
