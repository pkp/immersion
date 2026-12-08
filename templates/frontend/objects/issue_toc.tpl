{**
 * templates/frontend/objects/issue_toc.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief View of an Issue which displays a full table of contents.
 *
 * @uses $issue Issue The issue
 * @uses $issueTitle string Title of the issue. May be empty
 * @uses $issueSeries string Vol/No/Year string for the issue
 * @uses $issueGalleys array Galleys for the entire issue
 * @uses $hasAccess bool Can this user access galleys for this context?
 * @uses $publishedSubmissions array Lists of articles published in this issue
 *   sorted by section.
 * @uses $primaryGenreIds array List of file genre ids for primary file types
 * @uses $sectionHeading string Tag to use (h2, h3, etc) for section headings
 *}

<div class="container">
	<header class="issue__header">
		{if $requestedOp === "index"}
			<p class="issue__meta">{translate key="journal.currentIssue"}</p>
		{/if}
		{strip}
		{capture name="issueMetadata"}
			{if $issue->getShowVolume() || $issue->getShowNumber()}
				{if $issue->getShowVolume()}
					<span class="issue__volume">{translate key="issue.volume"} {$issue->getVolume()|escape}{if $issue->getShowNumber()}{translate key="common.commaListSeparator"}{/if}</span>
				{/if}
				{if $issue->getShowNumber()}
					<span class="issue__number">{translate key="issue.no"} {$issue->getNumber()|escape}</span>
				{/if}
			{/if}
			{if $issue->getShowTitle()}
				<span class="issue__localized_name">{$issue->getLocalizedTitle()|escape}</span>
			{/if}
		{/capture}

		{if $requestedPage === "issue" && $smarty.capture.issueMetadata|trim !== ""}
			<h1 class="issue__title">
				{$smarty.capture.issueMetadata}
			</h1>
		{elseif $smarty.capture.issueMetadata|trim !== ""}
			<h2 class="issue__title">
            	{$smarty.capture.issueMetadata}
			</h2>
		{/if}

		{* Issue DOI *}
		{assign var=doiObject value=$issue->getData('doiObject')}
		{if $doiObject}
			{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
			<p class="issue__doi">
				<span class="type">
					{capture assign=translatedDOI}{translate key="doi.readerDisplayName"}{/capture}
					{translate key="semicolon" label=$translatedDOI}
				</span>
				<span class="id">
                    <a href="{$doiUrl|escape}">
						{$doiUrl}
					</a>
				</span>
			</p>
		{/if}

		{if $includeIssuePublishDate && $issue->getDatePublished()}
			<p class="issue__meta">{translate key="plugins.themes.immersion.issue.published"} {$issue->getDatePublished()|date_format:$dateFormatLong}</p>
		{/if}
		{/strip}
	</header>

	{if $issue->getLocalizedDescription() || $issueGalleys}
		<section class="row issue-desc">
			{assign var=issueCover value=$issue->getLocalizedCoverImageUrl()}
			{if $issueCover}
				<a class="col-md-2" href="{url router=PKP\core\PKPApplication::ROUTE_PAGE op="view" page="issue" path=$issue->getBestIssueId()}">
					<img src="{$issueCover|escape}"{if $issue->getLocalizedCoverImageAltText() != ''} alt="{$issue->getLocalizedCoverImageAltText()|escape}"{/if} class="img-fluid">
				</a>
			{/if}
			{if $issue->getLocalizedDescription()}
				<div class="col-md-6">
					<h3 class="issue-desc__title">{translate key="plugins.themes.immersion.issue.description"}</h3>
					<div class="issue-desc__content">
						{assign var=stringLenght value=280}
						{assign var=issueDescription value=$issue->getLocalizedDescription()|strip_unsafe_html}
						{* Plain text for the shortened description: keep a space between blocks, but don't add one around inline tags *}
						{assign var=issueDescriptionText value=$issueDescription|regex_replace:'#</(p|div|li|h[1-6]|blockquote|td|th)>|<br\s*/?>#i':' '|strip_tags:false|unescape:"entity"|regex_replace:'/\s+/u':' '|trim}
						{if $issueDescriptionText|count_characters:true <= $stringLenght || $requestedPage == 'issue'}
							{$issueDescription}
						{else}
							{* Cut at $stringLenght characters, going back to a space only if there's one in the last 50 characters (e.g. not in Chinese or Japanese text) *}
							{assign var=issueDescriptionShort value=$issueDescriptionText|String_substr:0:($stringLenght+1)|regex_replace:'/\s+\S{0,50}$/u':''|String_substr:0:$stringLenght}
							{$issueDescriptionShort|escape}
							<span class="ellipsis">...</span>
							<a class="full-issue__link"
							   href="{url router=PKP\core\PKPApplication::ROUTE_PAGE op="view" page="issue" path=$issue->getBestIssueId()}">{translate key="plugins.themes.immersion.issue.fullIssueLink"}</a>
						{/if}
					</div>
				</div>
			{/if}
			{if $issueGalleys}
			<div class="col-md-6">
				{* Full-issue galleys *}
				<div class="issue-desc__galleys">
					<h3>
						{translate key="issue.fullIssue"}
					</h3>
					<ul class="issue-desc__btn-group">
						{foreach from=$issueGalleys item=galley}
							<li>
								{include file="frontend/objects/galley_link.tpl" parent=$issue purchaseFee=$currentJournal->getSetting('purchaseIssueFee') purchaseCurrency=$currentJournal->getSetting('currency')}
							</li>
						{/foreach}
					</ul>
				</div>
			</div>
			{/if}
		</section>
	{/if}
</div>

{foreach from=$publishedSubmissions item=section}
	{if $section.articles}
		{assign var='immersionColorPick' value=$section.sectionColor|escape}
		{assign var='isSectionDark' value=$section.isSectionDark}
		<section class="issue-section{if $isSectionDark} section_dark{/if}"{if $immersionColorPick} style="background-color: {$immersionColorPick};"{/if}>
			<div class="container">
				{if $section.title || $section.sectionDescription}
					<header class="row issue-section__header">
						{if $section.title}
							<h3 class="col-md-6 col-lg-3 issue-section__title">{$section.title|escape}</h3>
						{/if}
						{if $section.sectionDescription}
							<div class="col-md-6 col-lg-9 issue-section__desc">
								{$section.sectionDescription|strip_unsafe_html}
							</div>
						{/if}
					</header>
				{/if}
				<div class="row">
					<div class="col-12">
						<ol class="issue-section__toc">
							{foreach from=$section.articles item=article key=articleNumber}
								<li class="issue-section__toc-item">
									{include file="frontend/objects/article_summary.tpl"}
								</li>
							{/foreach}
						</ol>
					</div>
				</div>
			</div>
		</section>
	{/if}
{/foreach}
