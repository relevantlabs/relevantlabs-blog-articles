<?xml version="1.0" encoding="utf-8"?>
<xsl:comment>XSL stylesheet for transforming an XML-like output to CSV file.  See README.md or my blog page for usage information: https://relevantlabs.pl/2026/2026-08-05-popular-baby-names.html</xsl:comment>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <!-- Define output as a text format -->
  <xsl:output indent="no" method="text" />
  <!-- Establish parameters by name -->
  <xsl:param name="birth_year" />
  <xsl:param name="delimiter" select="','" />
  <xsl:param name="newline" select="'&#xa;'" />
  <xsl:param name="year_title" select="'birth_year'" />
  <xsl:param name="sex_title" select="'sex'" />
  <xsl:param name="name_title" select="'baby_name'" />
  <xsl:param name="count_title" select="'total_count'" />

  <!-- Loop through the XML elements and assign the values to appropriate parameters -->
  <xsl:template match="//entries">
    <xsl:for-each select="tr">
      <xsl:call-template name="csv-output">
        <xsl:with-param name="boy_name">
          <xsl:value-of select="td[2]" />
        </xsl:with-param>
        <xsl:with-param name="boy_total_count">
          <xsl:value-of select="translate(td[3], ',', '')" />
        </xsl:with-param>
        <xsl:with-param name="girl_name">
          <xsl:value-of select="td[4]" />
        </xsl:with-param>
        <xsl:with-param name="girl_total_count">
          <xsl:value-of select="translate(td[5], ',', '')" />
        </xsl:with-param>
      </xsl:call-template>
    </xsl:for-each>
  </xsl:template>

  <!-- Print CSV header -->
  <xsl:template match="/">
    <xsl:value-of select="$year_title" />
    <xsl:value-of select="$delimiter" />
    <xsl:value-of select="$sex_title" />
    <xsl:value-of select="$delimiter" />
    <xsl:value-of select="$name_title" />
    <xsl:value-of select="$delimiter" />
    <xsl:value-of select="$count_title" />
    <xsl:value-of select="$newline" />
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Generate CSV data rows -->
  <xsl:template name="csv-output">
    <xsl:param name="boy_name" />
    <xsl:param name="boy_sex" select="'m'" />
    <xsl:param name="boy_total_count" />
    <xsl:param name="girl_name" />
    <xsl:param name="girl_sex" select="'f'" />
    <xsl:param name="girl_total_count" />

    <!-- Retrieve boys' names with total count -->
    <xsl:if test="(string-length($boy_name) &gt; 1)
                   and ($boy_total_count &gt; 0)">
      <xsl:value-of select="$birth_year" />
      <xsl:value-of select="$delimiter" />
      <xsl:value-of select="$boy_sex" />
      <xsl:value-of select="$delimiter" />
      <xsl:value-of select="$boy_name" />
      <xsl:value-of select="$delimiter" />
      <xsl:value-of select="$boy_total_count" />
      <xsl:value-of select="$newline" />
    </xsl:if>

    <!-- Retrieve girls' names with total count -->
    <xsl:if test="(string-length($girl_name) &gt; 1)
                   and ($girl_total_count &gt; 0)">
      <xsl:value-of select="$birth_year" />
      <xsl:value-of select="$delimiter" />
      <xsl:value-of select="$girl_sex" />
      <xsl:value-of select="$delimiter" />
      <xsl:value-of select="$girl_name" />
      <xsl:value-of select="$delimiter" />
      <xsl:value-of select="$girl_total_count" />
      <xsl:value-of select="$newline" />
    </xsl:if>

  </xsl:template>
</xsl:stylesheet>
