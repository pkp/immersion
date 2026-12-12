{**
 * templates/frontend/objects/article_details.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief View of an Article which displays all details about the article.
 *  Expected to be primary object on the page.
 *
 * Many journals will want to add custom data to this object, either through
 * plugins which attach to hooks on the page or by editing the template
 * themselves. In order to facilitate this, a flexible layout markup pattern has
 * been implemented. If followed, plugins and other content can provide markup
 * in a way that will render consistently with other items on the page. This
 * pattern is used in the .main_entry column and the .entry_details column. It
 * consists of the following:
 *
 * <!-- Wrapper class which provides proper spacing between components -->
 * <div class="item">
 *     <!-- Title/value combination -->
 *     <div class="label">Abstract</div>
 *     <div class="value">Value</div>
 * </div>
 *
 * All styling should be applied by class name, so that titles may use heading
 * elements (eg, <h3>) or any element required.
 *
 * <!-- Example: component with multiple title/value combinations -->
 * <div class="item">
 *     <div class="sub_item">
 *         <div class="label">DOI</div>
 *         <div class="value">12345678</div>
 *     </div>
 *     <div class="sub_item">
 *         <div class="label">Published Date</div>
 *         <div class="value">2015-01-01</div>
 *     </div>
 * </div>
 *
 * <!-- Example: component with no title -->
 * <div class="item">
 *     <div class="value">Whatever you'd like</div>
 * </div>
 *
 * Core components are produced manually below, but can also be added via
 * plugins using the hooks provided:
 *
 * Templates::Article::Main
 * Templates::Article::Details
 *
 * @uses $article Submission This article
 * @uses $publication Publication The publication being displayed
 * @uses $firstPublication Publication The first published version of this article
 * @uses $currentPublication Publication The most recently published version of this article
 * @uses $issue Issue The issue this article is assigned to
 * @uses $section Section The journal section this article is assigned to
 * @uses $categories Category The category this article is assigned to
 * @uses $primaryGalleys array List of article galleys that are not supplementary or dependent
 * @uses $supplementaryGalleys array List of article galleys that are supplementary
 * @uses $keywords array List of keywords assigned to this article
 * @uses $pubIdPlugins Array of pubId plugins which this article may be assigned
 * @uses $licenseTerms string License terms.
 * @uses $licenseUrl string URL to license. Only assigned if license should be
 *   included with published submissions.
 * @uses $ccLicenseBadge string An image and text with details about the license
 *
 * @hook Templates::Article::Main []
 * @hook Templates::Article::Details []
 * @hook Templates::Article::Details::Reference []
 *}
<section class="col-md-8 article-page">
	<header class="article-page__header">
		{* Indicate if this is only a preview *}
		{if $publication->getData('status') !== PKP\submission\PKPSubmission::STATUS_PUBLISHED}
			<div class="article-page__alert" role="alert">
				{capture assign="submissionUrl"}{url page="dashboard" op="editorial" workflowSubmissionId=$article->getId()}{/capture}
				{translate key="submission.viewingPreview" url=$submissionUrl}
			</div>
    	{* Notification that this is an old version *}
		{elseif $currentPublication->getId() !== $publication->getId()}
		<div class="article-page__alert" role="alert">
			{capture assign="latestVersionUrl"}{url page="article" op="view" path=$article->getBestId()}{/capture}
			{translate key="submission.outdatedVersion"
				datePublished=$publication->getData('datePublished')|date_format:$dateFormatShort
				urlRecentVersion=$latestVersionUrl|escape
			}
		</div>
		{/if}

		{if $section}
			<p class="article-page__meta">{$section->getLocalizedTitle()|escape}</p>
		{else}
			<p class="article-page__meta">{translate key="article.article"}</p>
		{/if}

		{if $issue}
			<p class="article-page__meta">
				<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">{$issue->getIssueIdentification()|escape}</a>
			</p>
		{/if}

		<h1 class="article-page__title">
			<span>{$publication->getLocalizedFullTitle(null, 'html')|strip_unsafe_html}</span>
		</h1>

		{* authors list *}
		{if $publication->getData('authors')}
			{assign var="authors" value=$publication->getData('authors')->toArray()|array_values}
			<div class="article-page__meta">
				<ul class="authors-string">
					{foreach from=$authors item=authorString key=authorStringKey}
						{strip}
							<li class="authors-string__item">
								{capture}
									{* Link to the author's details when there's something to show, including the contributor role *}
									{assign var=authorStringUserGroup value=$userGroupsById[$authorString->getData('userGroupId')]}
									{if count($authorString->getAffiliations()) > 0 || $authorString->getLocalizedBiography() || $authorStringUserGroup->showTitle}
										{assign var=authorInfo value=true}
									{else}
										{assign var=authorInfo value=false}
									{/if}
								{/capture}
								{if $authorInfo}
									<a class="author-string__href" href="#author-{$authorStringKey+1}">
										<span>{$authorString->getFullName()|escape}</span>
										<sup class="author-symbol author-plus">&ThinSpace;&rtrif;</sup>
										<sup class="author-symbol author-minus hidden">&ThinSpace;&dtrif;</sup>
									</a>
									{else}
									<span class="author-string_href-none">
										<span>{$authorString->getFullName()|escape}</span>
									</span>
								{/if}
								{if $authorString->getData('orcid')}
                                    <a class="orcidImage img-wrapper" href="{$authorString->getData('orcid')|escape}">
										{if $authorString->hasVerifiedOrcid()}
											{$orcidIcon}
										{else}
											{$orcidUnauthenticatedIcon}
										{/if}
                                    </a>
                                {/if}
							</li>
						{/strip}
					{/foreach}
				</ul>
			</div>
			{* Authors *}
			{assign var="authorCount" value=$publication->getData('authors')|@count}
			{assign var="authorBioIndex" value=0}
			<div class="article-page__meta">
				<div class="article-details__authors">
					{foreach from=$authors item=author key=authorKey}
						<div class="article-details__author hidden" id="author-{$authorKey+1}">
							{if count($author->getAffiliations()) > 0}
								{foreach name="affiliations" from=$author->getAffiliations() item="affiliation"}
									{if $affiliation->getLocalizedName() || $affiliation->getRor()}
										<div class="article-details__author-affiliation">
											{if $affiliation->getLocalizedName()}{$affiliation->getLocalizedName()|escape}{/if}
											{if $affiliation->getRor()}
												<a class="rorImage" href="{$affiliation->getRor()|escape}">{$rorIdIcon|trim}</a>
											{/if}
										</div>
									{/if}
								{/foreach}
							{/if}
							{if $author->getLocalizedContributorRoleNames()}
								<div class="article-details__author-contributor-roles">
									{foreach $author->getLocalizedContributorRoleNames() as $contributorRoleName}
										{strip}
										{$contributorRoleName|escape}
										{if !$contributorRoleName@last}{translate key="common.commaListSeparator"}{/if}
										{/strip}
									{/foreach}
								</div>
							{/if}
							{if $author->getData('creditRoles')->isNotEmpty()}
								<div class="article-details__author-credit-roles">
									{foreach $author->getData('creditRoles') as $credit}
										{strip}
										{$creditRoleTerms.roles[$credit.role]|escape}
										{if $creditRoleTerms.degrees[$credit.degree]}
											&nbsp;({$creditRoleTerms.degrees[$credit.degree]|escape})
										{/if}
										{if !$credit@last}{translate key="common.commaListSeparator"}{/if}
										{/strip}
									{/foreach}
								</div>
							{/if}
							{if $author->getData('orcid')}
								<div class="article-details__author-orcid">
									<a href="{$author->getData('orcid')|escape}" target="_blank">
										{if $author->hasVerifiedOrcid()}
											{$orcidIcon}
										{else}
											{$orcidUnauthenticatedIcon}
										{/if}
										{$author->getOrcidDisplayValue()|escape}
									</a>
								</div>
							{/if}
							{if $author->getLocalizedBiography()}
								<br/>
								<a class="modal-trigger" href="#modalAuthorBio-{$authorKey+1}" data-bs-toggle="modal"
								   data-target="#modalAuthorBio-{$authorKey+1}">
									{translate key="plugins.themes.immersion.article.biography"}
								</a>
								{* author's biography *}
								<div class="modal fade bio-modal" id="modalAuthorBio-{$authorKey+1}" tabindex="-1"
								     role="dialog">
									<div class="modal-dialog" role="document">
										<div class="modal-content">
											<button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="{translate|escape key="common.close"}"></button>
											<div class="modal-body">
												<h2 class="visually-hidden">{translate key="submission.authorBiography"}</h2>
												{$author->getLocalizedBiography()|strip_unsafe_html}
											</div>
										</div>
									</div>
								</div>
							{/if}
						</div>
					{/foreach}
				</div>
			</div>
		{/if}
	</header>

	{* Article Galleys *}
	{if $primaryGalleys || $supplementaryGalleys || $jatsDownloadUrl}
		<div class="article-page__galleys">
			{if $primaryGalleys || $jatsDownloadUrl}
				<ul class="list-galleys primary-galleys">
					{foreach from=$primaryGalleys item=galley}
						<li>
							{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
						</li>
					{/foreach}
					{if $jatsDownloadUrl}
						<li>
							<a class="article__btn xml" href="{$jatsDownloadUrl|escape}">
								{translate key="publication.jats.download"}
							</a>
						</li>
					{/if}
				</ul>
			{/if}
			{if $supplementaryGalleys}
				<ul class="list-galleys supplementary-galleys">
					{foreach from=$supplementaryGalleys item=galley}
						<li>
							{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley isSupplementary="1"}
						</li>
					{/foreach}
				</ul>
			{/if}
		</div>
	{/if}

	<div class="article-page__meta">

		<dl>
			{* DOI *}
			{assign var=doiObject value=$publication->getData('doiObject')}
			{if $doiObject}
				{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
				<dt>
					{capture assign=translatedDOI}{translate key="doi.readerDisplayName"}{/capture}
					{translate key="semicolon" label=$translatedDOI}
				</dt>
				<dd>
					<a href="{$doiUrl}">
						{$doiUrl}
					</a>
				</dd>
			{/if}

			{* PubIds (requires plugins) *}
			{foreach from=$pubIdPlugins item=pubIdPlugin}
				{if $pubIdPlugin->getPubIdType() == 'doi'}
					{continue}
				{/if}
				{assign var=pubId value=$publication->getStoredPubId($pubIdPlugin->getPubIdType())}
				{if $pubId}
					<dt>
						{$pubIdPlugin->getPubIdDisplayType()|escape}
					</dt>
					<dd>
						{if $pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
							<a id="pub-id::{$pubIdPlugin->getPubIdType()|escape}" href="{$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}">
								{$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
							</a>
						{else}
							{$pubId|escape}
						{/if}
					</dd>
				{/if}
			{/foreach}

			{* Dates *}
			{if $article->getData('dateSubmitted')}
				<dt>
					{translate key="submissions.submitted"}
				</dt>
				<dd>
					{$article->getData('dateSubmitted')|escape|date_format:$dateFormatLong}
				</dd>
			{/if}

			{if $publication->getData('datePublished')}
				<dt>
					{translate key="submissions.published"}
				</dt>
				<dd>
					{* If this is the original version *}
					{if $firstPublication->getID() === $publication->getId()}
						{$firstPublication->getData('datePublished')|date_format:$dateFormatLong}
					{* If this is an updated version *}
					{else}
						{translate key="submission.updatedOn" datePublished=$firstPublication->getData('datePublished')|date_format:$dateFormatLong dateUpdated=$publication->getData('datePublished')|date_format:$dateFormatLong}
					{/if}
				</dd>
				{if count($article->getPublishedPublications()) > 1}
					<dt>
						{translate key="submission.versions"}
					</dt>
					<dd>
						<ul class="article-page__versions">
							{foreach from=array_reverse($article->getPublishedPublications()) item=iPublication}
								{capture assign="name"}{translate key="submission.versionIdentity" datePublished=$iPublication->getData('datePublished')|date_format:$dateFormatLong version=$iPublication->getData('versionString')}{/capture}
								<li>
									{if $iPublication->getId() === $publication->getId()}
										{$name}
									{elseif $iPublication->getId() === $currentPublication->getId()}
										<a href="{url page="article" op="view" path=$article->getBestId()}">{$name}</a>
									{else}
										<a href="{url page="article" op="view" path=$article->getBestId()|to_array:"version":$iPublication->getId()}">{$name}</a>
									{/if}
								</li>
							{/foreach}
						</ul>
					</dd>
				{/if}
			{/if}

		</dl>
	</div><!-- .article-page__meta-->

	{* Abstract *}
	{if $publication->getLocalizedData('abstract')}
		<div class="article-page__abstract">
			<h3 class="label">{translate key="article.abstract"}</h3>
			{$publication->getLocalizedData('abstract')|strip_unsafe_html}
		</div>
	{/if}

	{* Plain language summary *}
	{if $publication->getLocalizedData('plainLanguageSummary')}
		<div class="article-page__plain-language-summary">
			<h3 class="label">{translate key="submission.plainLanguageSummary"}</h3>
			{$publication->getLocalizedData('plainLanguageSummary')|strip_unsafe_html}
		</div>
	{/if}

	{* References *}
	{if count($parsedCitations) || (string) $publication->getData('citationsRaw')}
		<div class="article-page__references">
			<h3 class="label">
				{translate key="submission.citations"}
			</h3>
			{if count($parsedCitations)}
				<ol class="references">
					{foreach from=$parsedCitations item="parsedCitation"}
						<li>{$parsedCitation->getRawCitationWithLinks()|strip_unsafe_html} {call_hook name="Templates::Article::Details::Reference" citation=$parsedCitation}</li>
					{/foreach}
				</ol>
			{else}
				<div class="references">
					{$publication->getData('citationsRaw')|escape|nl2br}
				</div>
			{/if}
		</div>
	{/if}

	{* Public comments *}
	{if $enablePublicComments}
		<div class="article-page__comments" id="public-comments" data-vue-root>
			<h3 class="label">{translate key="manager.userComment.comments"}</h3>
			<pkp-comments v-bind='{$userCommentsInitConfig|json_encode}'></pkp-comments>
		</div>
	{/if}

	{* Hook for plugins under the main block, like Recommend Articles by Author *}
	{call_hook name="Templates::Article::Main"}

	{* Usage statistics chart*}
	{if $activeTheme->getOption('displayStats') != 'none'}
		{$activeTheme->displayUsageStatsGraph($article->getId())}
		<section class="item downloads_chart">
			<h2 class="label">
				{translate key="plugins.themes.immersion.displayStats.downloads"}
			</h2>
			<div class="value">
				<canvas class="usageStatsGraph" data-object-type="Submission" data-object-id="{$article->getId()|escape}"></canvas>
				<div class="usageStatsUnavailable" data-object-type="Submission" data-object-id="{$article->getId()|escape}">
					{translate key="plugins.themes.immersion.displayStats.noStats"}
				</div>
			</div>
		</section>
	{/if}
</section>


<aside class="col-md-4 offset-lg-1 col-lg-3 article-sidebar">

	{* Article/Issue cover image *}
	{if $publication->getLocalizedData('coverImage') || ($issue && $issue->getLocalizedCoverImage())}
		<h2 class="visually-hidden">{translate key="plugins.themes.immersion.article.figure"}</h2>
		<figure>
			{if $publication->getLocalizedData('coverImage')}
				{assign var="coverImage" value=$publication->getLocalizedData('coverImage')}
				<img
					class="img-fluid"
					src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}"
					alt="{$coverImage.altText|escape|default:''}"
				>
			{else}
				<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
					<img
						class="img-fluid"
					  src="{$issue->getLocalizedCoverImageUrl()|escape}"
						alt="{$issue->getLocalizedCoverImageAltText()|escape|default:''}"
					>
				</a>
			{/if}
		</figure>
	{/if}

	{* Keywords *}
	{if !empty($publication->getLocalizedData('keywords'))}
		<h2 class="article-side__title">{translate key="article.subject"}</h2>
		<ul>
			{foreach name=keywords from=$publication->getLocalizedData('keywords') item=keyword}
				<li>{$keyword.name|escape}</li>
			{/foreach}
		</ul>
	{/if}

	{* Display categories *}
	{if $categories}
		<h2 class="article-side__title">{translate key="category.category"}</h2>
		<ul>
			{foreach from=$categories item=category}
				<li><a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|escape}">{$category->getLocalizedTitle()|escape}</a></li>
			{/foreach}
		</ul>
	{/if}

	{* Article number *}
	{if $publication->getData('articleNumber')}
		<h2 class="article-side__title">{translate key="submission.articleNumber"}</h2>
		<p>{$publication->getData('articleNumber')|escape}</p>
	{/if}

	{* Data Availability Statement *}
	{assign 'dataAvailability' $publication->getLocalizedData('dataAvailability')}
	{if $dataAvailability}
		<div class="article-side__data-availability" id="data-availability-statement">
			<h2 class="article-side__title">
				{translate key="submission.dataAvailability"}
			</h2>
			{$dataAvailability|strip_unsafe_html}
		</div>
	{/if}

	{* Funding Statement *}
	{if $publication->getLocalizedData('fundingStatement')}
		<div class="article-side__funding-statement" id="funding-statement">
			<h2 class="article-side__title">
				{translate key="submission.fundingStatement"}
			</h2>
			{$publication->getLocalizedData('fundingStatement')|strip_unsafe_html}
		</div>
	{/if}

	{* Funders *}
	{if $article->getData('funders')->isNotEmpty()}
		<div class="article-side__funders" id="funding-data">
			<h2 class="article-side__title">
				{translate key="submission.funders"}
			</h2>
			<ul>
				{foreach from=$article->getData('funders') item=funder}
					<li>
						<span class="funder">
							{$funder->getLocalizedData('name')|escape}
							{if $funder->ror}<a class="rorImage" href="{$funder->ror|escape}">{$rorIdIcon|trim}</a>{/if}
						</span>
						{if $funder->grants}
							<ul>
								{foreach from=$funder->grants item=grant}
									<li>
										{if $grant.grantName}<span>{$grant.grantName|escape}</span><br />{/if}
										{if $grant.grantNumber}<span>{translate key="submission.funders.funder.grant.number"} {$grant.grantNumber|escape}</span><br />{/if}
										{if $grant.grantDoi}<span>{translate key="submission.funders.funder.grant.doi"} <a href="https://doi.org/{$grant.grantDoi|escape}">https://doi.org/{$grant.grantDoi|escape}</a></span>{/if}
									</li>
								{/foreach}
							</ul>
						{/if}
					</li>
				{/foreach}
			</ul>
		</div>
	{/if}

	{* Licensing info *}
	{assign 'licenseTerms' $currentContext->getLocalizedData('licenseTerms')}
	{assign 'copyrightHolder' $publication->getLocalizedData('copyrightHolder')}
	{* overwriting deprecated variables *}
	{assign 'licenseUrl' $publication->getData('licenseUrl')}
	{assign 'copyrightYear' $publication->getData('copyrightYear')}

	{if $licenseTerms || $licenseUrl}
		<div class="copyright-info">
			{if $licenseUrl}
				{if $ccLicenseBadge}
					{if $copyrightHolder}
						<p>{translate|escape key="submission.copyrightStatement" copyrightHolder=$copyrightHolder copyrightYear=$copyrightYear}</p>
					{/if}
					{$ccLicenseBadge}
				{else}
					<a href="{$licenseUrl|escape}" class="copyright">
						{if $copyrightHolder}
							{translate|escape key="submission.copyrightStatement" copyrightHolder=$copyrightHolder copyrightYear=$copyrightYear}
						{else}
							{translate key="submission.license"}
						{/if}
					</a>
				{/if}
			{/if}

			{* License terms modal *}
			{if $licenseTerms}
				<button type="button" class="btn btn-secondary copyright-notice__modal" data-bs-toggle="modal" data-bs-target="#copyrightModal">
					{translate key="about.copyrightNotice"}
				</button>
				<div class="modal fade" id="copyrightModal" tabindex="-1" role="dialog"
				     aria-labelledby="copyrightModalTitle" aria-hidden="true">
					<div class="modal-dialog" role="document">
						<div class="modal-content">
							<div class="modal-header">
								<h5 class="modal-title"
								    id="copyrightModalTitle">{translate key="about.copyrightNotice"}</h5>
								<button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="{translate|escape key="common.close"}"></button>
							</div>
							<div class="modal-body">
								{$licenseTerms|strip_unsafe_html}
							</div>
							<div class="modal-footer">
								<button type="button" class="btn btn-primary"
								        data-bs-dismiss="modal">{translate key="common.close"}</button>
							</div>
						</div>
					</div>
				</div>
			{/if}
		</div>
	{/if}
	{call_hook name="Templates::Article::Details"}

</aside>
