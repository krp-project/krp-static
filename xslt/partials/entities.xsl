<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:tei="http://www.tei-c.org/ns/1.0"
    version="2.0" exclude-result-prefixes="xsl tei xs">
    <xsl:template match="tei:bibl" name="bibl_detail">
        <dl>
            <!-- CHANGE: provide full citation of work, with format depending on text type;
                 for now, this follows the conventions of https://gonline.univie.ac.at/fileadmin/user_upload/gonline/Schreibprozess/Zitierregeln_IfGeschichte_2025.pdf-->
            <xsl:if test="@type">
                <dt>Referenz</dt>
                <dd>

                    <p>
                        <!-- in any case start with author(s) -->
                        <xsl:if test="./tei:author/tei:persName">
                            <xsl:for-each select="./tei:author">
                                <a href="{substring-after(@ref, '#')}.html">
                                    <xsl:choose>
                                        <xsl:when test="tei:persName/tei:forename and tei:persName/tei:surname">
                                            <xsl:value-of select="concat(tei:persName/tei:forename, '&#32;')"/>
                                            <span class="italic">
                                                <xsl:value-of select="tei:persName/tei:surname"/>
                                            </span>
                                        </xsl:when>
                                        <xsl:otherwise>
                                            <span class="italic">
                                                <xsl:value-of select="tei:persName"/>
                                            </span>
                                        </xsl:otherwise>
                                    </xsl:choose>
                                </a>
                                <xsl:value-of select="',&#32;'"/>
                            </xsl:for-each>
                        </xsl:if>

                        <xsl:choose>
                            <!-- monograph title for monograph text types -->
                            <xsl:when test="@type='book' or @type='doctoral_thesis'">
                                <xsl:value-of select="./tei:title[@level='m']"/>
                            </xsl:when>
                            <!-- upper-level and lower-level titles plus editors for other text types -->
                            <xsl:when test="@type='article_in_collection' or @type='article_in_journal' or @type='encyclopedia_entry'">
                                <xsl:value-of select="./tei:title[@level='a']"/>
                                <xsl:value-of select="'.&#32;In:&#32;'"/>
                                <xsl:if test="./tei:editor/tei:persName">
                                    <xsl:variable name="editor-no" as="xs:integer" select="count(tei:editor)"/>
                                    <xsl:for-each select="./tei:editor">
                                        <a href="{substring-after(@ref, '#')}.html">
                                            <xsl:choose>
                                                <xsl:when test="tei:persName/tei:forename and tei:persName/tei:surname">
                                                    <xsl:value-of select="concat(tei:persName/tei:forename, '&#32;')"/>
                                                    <span class="italic">
                                                        <xsl:value-of select="tei:persName/tei:surname"/>
                                                    </span>
                                                </xsl:when>
                                                <xsl:otherwise>
                                                    <span class="italic">
                                                        <xsl:value-of select="tei:persName"/>
                                                    </span>
                                                </xsl:otherwise>
                                            </xsl:choose>
                                        </a>
                                        <xsl:if test="($editor-no > 1) and ($editor-no > position())">
                                            <xsl:value-of select="', '"/>
                                        </xsl:if>
                                    </xsl:for-each>
                                    <xsl:value-of select="'&#32;(Hg.),&#32;'"/>
                                </xsl:if>
                                <xsl:if test="./tei:title[@level='m']">
                                    <xsl:value-of select="./tei:title[@level='m']"/>
                                </xsl:if>
                                <xsl:if test="./tei:title[@level='j']">
                                    <xsl:value-of select="./tei:title[@level='j']"/>
                                </xsl:if>
                            </xsl:when>
                        </xsl:choose>

                        <!-- add volume and issue numbers, but handle volumes of series further below -->
                        <xsl:choose>
                            <xsl:when test="not(./tei:title[@level='s']) and @type='article_in_journal'">
                                <xsl:if test="./tei:biblScope[@unit='volume']">
                                    <xsl:value-of select="concat('&#32;', ./tei:biblScope[@unit='volume'])"/>
                                </xsl:if>
                                <xsl:if test="./tei:biblScope[@unit='issue']">
                                    <xsl:value-of select="concat(',&#32;', ./tei:biblScope[@unit='issue'])"/>
                                </xsl:if>
                            </xsl:when>
                            <xsl:when test="not(./tei:title[@level='s']) and @type='encyclopedia_entry'">
                                <xsl:if test="./tei:biblScope[@unit='volume']">
                                    <xsl:value-of select="concat(',&#32;', ./tei:biblScope[@unit='volume'])"/>
                                </xsl:if>
                            </xsl:when>
                        </xsl:choose>


                        <xsl:choose>
                            <!-- if not journal article, add publication info in brackets -->
                            <xsl:when test="@type='book' or @type='doctoral_thesis' or @type='article_in_collection' or @type='encyclopedia_entry'">
                                <xsl:if test="./tei:date[@type='published']/@when-iso or ./tei:publisher or ./tei:title[@level='s']">
                                    <xsl:value-of select="'&#32;('"/>
                                    <xsl:if test="./tei:title[@level='s']">
                                        <xsl:value-of select="./tei:title[@level='s']"/>
                                        <xsl:if test="./tei:biblScope[@unit='volume']">
                                            <xsl:value-of select="',&#32;'"/>
                                            <xsl:value-of select="./tei:biblScope[@unit='volume']"/>
                                        </xsl:if>
                                        <xsl:value-of select="',&#32;'"/>
                                    </xsl:if>
                                    <!-- mark doctoral thesis as such -->
                                    <xsl:if test="./tei:date[@type='published']/@when-iso">
                                        <xsl:if test="@type='doctoral_thesis'">
                                            <xsl:value-of select="'Diss.&#32;'"/>
                                        </xsl:if>
                                        <xsl:if test="./tei:publisher">
                                            <a href="{substring-after(./tei:publisher/@ref, '#')}.html">
                                                <xsl:value-of select="./tei:publisher"/>
                                            </a>
                                            <xsl:value-of select="'&#32;'"/>
                                        </xsl:if>
                                        <xsl:value-of select="./tei:date[@type='published']/@when-iso"/>
                                    </xsl:if>
                                    <xsl:value-of select="')'"/>
                                </xsl:if>
                            </xsl:when>
                            <!-- if journal article, add only publication date in brackets -->
                            <xsl:when test="@type='article_in_journal'">
                                <xsl:if test="./tei:date[@type='published']/@when-iso">
                                    <xsl:value-of select="concat('&#32;(', ./tei:date[@type='published']/@when-iso, ')')"/>
                                </xsl:if>
                            </xsl:when>
                        </xsl:choose>

                        <!-- add page range if there is any -->
                        <xsl:if test="./tei:biblScope[@unit='page']">
                            <xsl:value-of select="'&#32;'"/>
                            <xsl:choose>
                                <xsl:when test="./tei:biblScope[@unit='page']/@to = ./tei:biblScope[@unit='page']/@from">
                                    <xsl:value-of select="./tei:biblScope[@unit='page']/@to"/>
                                </xsl:when>
                                <xsl:when test="./tei:biblScope[@unit='page']/@to != ./tei:biblScope[@unit='page']/@from">
                                    <xsl:value-of select="concat(./tei:biblScope[@unit='page']/@to, '-', ./tei:biblScope[@unit='page']/@from)"/>
                                </xsl:when>
                                <xsl:otherwise>
                                    <xsl:value-of select="./tei:biblScope[@unit='page']"/>
                                </xsl:otherwise>
                            </xsl:choose>
                        </xsl:if>

                        <xsl:if test="./tei:idno[@subtype='DOI'] or ./tei:ref[@target]">
                            <xsl:value-of select="',&#32;'"/>
                            <xsl:choose>
                                <xsl:when test="./tei:idno[@subtype='DOI']">
                                    <a href="{./tei:idno[@subtype='DOI']}">
                                        <xsl:value-of select="./tei:idno[@subtype='DOI']"/>
                                    </a>
                                </xsl:when>
                                <xsl:when test="./tei:ref[@target] and not(./tei:idno[@subtype='DOI'])">
                                    <a href="{./tei:ref/@target}">
                                        <xsl:value-of select="./tei:ref/@target"/>
                                    </a>
                                </xsl:when>
                            </xsl:choose>
                            <xsl:if test="./tei:date[@type='accessed']/@when-iso">
                                <xsl:value-of select="concat('&#32;(', normalize-space(./tei:date[@type='accessed']/@when-iso), ')')"/>
                            </xsl:if>
                        </xsl:if>

                        <xsl:value-of select="'.'"/>

                    </p>

                </dd>
                <!-- <xsl:for-each select="./tei:author">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="@key">
                                <a href="{@key}.html">
                                    <xsl:value-of select="string-join(.//text())"/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="string-join(.//text())"/>
                            </xsl:otherwise>
                        </xsl:choose>

                    </dd>
                </xsl:for-each> -->
            </xsl:if>
            <!-- <xsl:if test="./tei:date">
                <dt>Datum</dt>
                <dd>
                    <xsl:value-of select="./tei:date"/>
                </dd>
            </xsl:if> -->
            <!-- <xsl:if test="./tei:idno">
                <dt>Identifiers</dt>
                <xsl:for-each select="./tei:idno">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="."/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="."/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
                 </xsl:if> -->
            <!-- CHANGE: model identifier-display after akademie-static -->
            <xsl:if test="./tei:idno[@type='ISSN']/text()">
                <dt>ISSN</dt>
                <dd>
                    <xsl:value-of select="./tei:idno[@type='ISSN']"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@type='ISBN']/text()">
                <dt>ISBN</dt>
                <dd>
                    <xsl:value-of select="./tei:idno[@type='ISBN']"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='MPR']/text()">
                <dt>MPR</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='MPR']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='MPR'], '/')[last() - 1]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:noteGrp/tei:note[@type = 'mentions']">
                <dt>Erwähnt in</dt>
                <xsl:for-each select="./tei:noteGrp/tei:note[@type = 'mentions']">
                    <dd>
                        <a href="{replace(@target, '.xml', '.html')}">
                            <xsl:value-of select="./text()"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
        </dl>
    </xsl:template>

    <xsl:template match="tei:org" name="org_detail">
        <dl>
            <xsl:if test="./tei:orgName">
                <dt>Name</dt>
                <xsl:for-each select="./tei:orgName">
                    <dd>
                        <xsl:value-of select="."/>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test="./tei:desc">
                <dt>Beschreibung</dt>
                <dd>
                    <xsl:value-of select="./tei:desc"/>
                </dd>
            </xsl:if>
            <!-- <xsl:if test="./tei:idno">
                <dt>Identifiers</dt>
                <xsl:for-each select="./tei:idno">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="."/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="."/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
            </xsl:if> -->
            <!-- CHANGE: model identifier-display after akademie-static -->
            <xsl:if test="./tei:idno[@subtype='GND']/text()">
                <dt>GND</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='GND']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                <dt>Wikidata</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='WIKIDATA']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='MPR']/text()">
                <dt>MPR</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='MPR']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='MPR'], '/')[last() - 1]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:note">
                <dt>Notiz</dt>
                <dd>
                    <xsl:value-of select="./tei:note"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:noteGrp/tei:note[@type = 'mentions']">
                <dt>Erwähnt in</dt>
                <xsl:for-each select="./tei:noteGrp/tei:note[@type = 'mentions']">
                    <dd>
                        <a href="{replace(@target, '.xml', '.html')}">
                            <xsl:value-of select="./text()"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
        </dl>
    </xsl:template>

    <xsl:template match="tei:person" name="person_detail">

        <dl>
            <xsl:if test="./tei:birth/tei:date">
                <dt>Geburtsdatum</dt>
                <dd>
                    <xsl:value-of select="./tei:birth/tei:date"/>
                </dd>
            </xsl:if>
            <!-- CHANGE: add birth place information as in akademie-static; link to place page if referenced -->
            <xsl:if test="./tei:birth/tei:placeName">
                <dt>Geburtsort</dt>
                <dd>
                    <xsl:choose>
                        <xsl:when test="./tei:birth/tei:placeName/@ref">
                            <a href="{substring-after(./tei:birth/tei:placeName/@ref, '#')}.html">
                                <xsl:value-of select="./tei:birth/tei:placeName"/>
                            </a>
                        </xsl:when>
                        <xsl:otherwise>
                            <xsl:value-of select="./tei:birth/tei:placeName"/>
                        </xsl:otherwise>
                    </xsl:choose>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:death/tei:date">
                <dt>Sterbedatum</dt>
                <dd>
                    <xsl:value-of select="./tei:death/tei:date"/>
                </dd>
            </xsl:if>
             <!-- CHANGE: add death place information as in akademie-static; link to place page if referenced -->
            <xsl:if test="./tei:death/tei:placeName">
                <dt>Sterbeort</dt>
                <dd>
                    <xsl:choose>
                        <xsl:when test="./tei:death/tei:placeName/@ref">
                            <a href="{substring-after(./tei:death/tei:placeName/@ref, '#')}.html">
                                <xsl:value-of select="./tei:death/tei:placeName"/>
                            </a>
                        </xsl:when>
                        <xsl:otherwise>
                            <xsl:value-of select="./tei:death/tei:placeName"/>
                        </xsl:otherwise>
                    </xsl:choose>
                </dd>
            </xsl:if>
            <!-- CHANGE: add occupation information as in akademie-static -->
            <xsl:if test="./tei:occupation">
                <dt>Funktion</dt>
                <dd>
                    <xsl:value-of select="./tei:occupation"/>
                </dd>
            </xsl:if>
            <!-- <xsl:if test="./tei:idno">
                <dt>Identifiers</dt>
                <xsl:for-each select="./tei:idno">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="."/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="."/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
            </xsl:if> -->
            <!-- CHANGE: model identifier-display after akademie-static -->
            <xsl:if test="./tei:idno[@subtype='GND']/text()">
                <dt>GND</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='GND']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                <dt>Wikidata</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='WIKIDATA']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='MPR']/text()">
                <dt>MPR</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='MPR']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='MPR'], '/')[last() - 1]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:noteGrp/tei:note[@type = 'mentions']">
                <dt>Erwähnt in</dt>
                <!-- <dd> -->
                <!-- CHANGE: move dd inside for-each loop so that every mention gets own entry -->
                    <xsl:for-each select="./tei:noteGrp/tei:note[@type = 'mentions']">
                    <dd>
                        <a href="{replace(@target, '.xml', '.html')}">
                            <xsl:value-of select="./text()"/>
                        </a>
                    </dd>
                    </xsl:for-each>
                <!-- </dd> -->
            </xsl:if>
        </dl>
    </xsl:template>
    
    <xsl:template match="tei:place" name="place_detail">
        <dl>
            <dt>Ortsname</dt>
            <dd>
                <xsl:choose>
                    <xsl:when test="./tei:settlement/tei:placeName">
                        <xsl:value-of select="./tei:settlement/tei:placeName"/>
                    </xsl:when>
                    <xsl:otherwise>
                        <!-- <xsl:value-of select="./tei:placeName"/> -->
                        <!-- CHANGE: display only main label; don't merge with alternative label -->
                        <xsl:value-of select="./tei:placeName[1]"/>
                    </xsl:otherwise>
                </xsl:choose>
            </dd>
            <!-- CHANGE: display alternative label separately -->
            <xsl:if test="./tei:placeName[@type = 'alt']">
                <dt>Alternativ</dt>
                <dd>
                    <xsl:value-of select="./tei:placeName[@type = 'alt']"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:location[@type = 'located_in_place']">
                <dt>Teil von</dt>
                <xsl:for-each select="./tei:location[@type = 'located_in_place']">
                    <dd>
                        <a href="{./tei:placeName/@key}.html">
                            <xsl:value-of select="./tei:placeName"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test="./tei:country">
                <dt>Land</dt>
                <dd>
                    <xsl:value-of select="./tei:country"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:settlement">
                <dt>Ortstyp</dt>
                <dd>
                    <xsl:value-of select="./tei:settlement/@type"/>, <xsl:value-of
                        select="./tei:desc[@type = 'entity_type']"/>
                </dd>
            </xsl:if>
            <!-- <xsl:if test="./tei:idno">
                <dt>Identifiers</dt>
                <xsl:for-each select="./tei:idno">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="."/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="."/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
            </xsl:if> -->
            <!-- CHANGE: model identifier-display after akademie-static -->
            <xsl:if test="./tei:idno[@subtype='GND']/text()">
                <dt>GND</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='GND']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                <dt>Wikidata</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='WIKIDATA']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='GEONAMES']/text()">
                <dt>GeoNames</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='GEONAMES']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='GEONAMES'], '/')[last() - 1]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='MPR']/text()">
                <dt>MPR</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='MPR']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='MPR'], '/')[last() - 1]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test=".//tei:location">
                <dt>Breitengrad</dt>
                <dd>
                    <xsl:value-of select="tokenize(./tei:location[1]/tei:geo[1], '\s')[1]"/>
                </dd>
            </xsl:if>
            <xsl:if test=".//tei:location">
                
                <dt>Längengrad</dt>
                <dd>
                    <xsl:value-of select="tokenize(./tei:location[1]/tei:geo[1], '\s')[2]"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:noteGrp/tei:note[@type = 'mentions']">
                <dt>Erwähnt in</dt>
                <xsl:for-each select="./tei:noteGrp/tei:note[@type = 'mentions']">
                    <dd>
                        <a href="{replace(@target, '.xml', '.html')}">
                            <xsl:value-of select="./text()"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
        </dl>
    </xsl:template>

    <!-- CHANGE: add template for event-entity display -->
    <xsl:template match="tei:event" name="event_detail">
        <dl>
            <xsl:if test="./tei:eventName">
                <dt>Name</dt>
                <xsl:for-each select="./tei:eventName">
                    <dd>
                        <xsl:value-of select="."/>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test="@notBefore-iso">
                <dt>Datum</dt>
                <xsl:choose>
                    <xsl:when test="@notBefore-iso = @notAfter-iso">
                        <dd>
                            <xsl:value-of select="@notBefore-iso"/>
                        </dd>
                    </xsl:when>
                    <xsl:when test="@notBefore-iso != @notAfter-iso">
                        <dd>
                            <xsl:value-of select="concat(@notBefore-iso, '--', @notAfter-iso)"/>
                        </dd>
                    </xsl:when>
                </xsl:choose>
            </xsl:if>
            <xsl:if test="./tei:desc">
                <dt>Beschreibung</dt>
                <dd>
                    <xsl:value-of select="./tei:desc"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='GND']/text()">
                <dt>GND</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='GND']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='GND'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='WIKIDATA']/text()">
                <dt>Wikidata</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='WIKIDATA']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='WIKIDATA'], '/')[last()]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno[@subtype='MPR']/text()">
                <dt>MPR</dt>
                <dd>
                    <a href="{./tei:idno[@subtype='MPR']}">
                        <xsl:value-of select="tokenize(./tei:idno[@subtype='MPR'], '/')[last() - 1]"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:note">
                <dt>Notiz</dt>
                <dd>
                    <xsl:value-of select="./tei:note"/>
                </dd>
            </xsl:if>
            <xsl:if test="@ref">
                <dt>Referenz-URL</dt>
                <dd>
                    <a href="{@ref}">
                        <xsl:value-of select="@ref"/>
                    </a>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:noteGrp/tei:note[@type = 'mentions']">
                <dt>Erwähnt in</dt>
                <xsl:for-each select="./tei:noteGrp/tei:note[@type = 'mentions']">
                    <dd>
                        <a href="{replace(@target, '.xml', '.html')}">
                            <xsl:value-of select="./text()"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
        </dl>
    </xsl:template>

</xsl:stylesheet>
