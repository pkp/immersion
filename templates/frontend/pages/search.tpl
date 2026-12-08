{**
 * templates/frontend/pages/search.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief Display the page to search and view search results.
 *
 * @uses $query Value of the primary search query
 * @uses $authors Value of the authors search filter
 * @uses $dateFrom Value of the date from search filter (published after).
 *  Value is a single string: YYYY-MM-DD HH:MM:SS
 * @uses $dateTo Value of the date to search filter (published before).
 *  Value is a single string: YYYY-MM-DD HH:MM:SS
 * @uses $yearStart Earliest year that can be used in from/to filters
 * @uses $yearEnd Latest year that can be used in from/to filters
 *}
{include file="frontend/components/header.tpl" pageTitle="common.search"}

<main class="container main__content" id="immersion_content_main">
	<section>
		<header>
			<h1>
				<span>{translate key="common.search"}</span>
			</h1>
		</header>

		<div class="row">
			<aside class="col-md-4 search">
				{capture name="searchFormUrl"}{url op="search" escape=false}{/capture}
				{assign var=formUrlParameters value=[]}{* Prevent Smarty warning *}
				{$smarty.capture.searchFormUrl|parse_url:$smarty.const.PHP_URL_QUERY|default:""|parse_str:$formUrlParameters}
				<form class="search__form" method="get" action="{$smarty.capture.searchFormUrl|strtok:"?"|escape}">
					{foreach from=$formUrlParameters key=paramKey item=paramValue}
						<input type="hidden" name="{$paramKey|escape}" value="{$paramValue|escape}"/>
					{/foreach}
					<div class="form-group form-group-query">
						<label for="query">
							{translate key="common.searchQuery"}
						</label>
						<input type="search" class="form-control search__control" id="query" name="query" value="{$query|escape}">
					</div>
					<div class="form-group form-group-authors">
						<label for="authors">
							{translate key="search.author"}
						</label>
						<input type="text" class="form-control search__control" id="authors" name="authors" value="{$authors|escape}">
					</div>
					<div class="form-group form-group-date-from">
						<label for="dateFromYear">
							{translate key="search.dateFrom"}
						</label>
						<div class="form-control-date form-row">
							{capture name="dateFromYearLabel"}{translate key="search.dateFrom"} {translate key="common.year"}{/capture}
							{capture name="dateFromMonthLabel"}{translate key="search.dateFrom"} {translate key="common.month"}{/capture}
							{capture name="dateFromDayLabel"}{translate key="search.dateFrom"} {translate key="common.day"}{/capture}
							{assign var=dateFromYearLabelEsc value=$smarty.capture.dateFromYearLabel|escape}
							{assign var=dateFromMonthLabelEsc value=$smarty.capture.dateFromMonthLabel|escape}
							{assign var=dateFromDayLabelEsc value=$smarty.capture.dateFromDayLabel|escape}
							{capture name="dateFromYearExtra"}aria-label="{$dateFromYearLabelEsc}"{/capture}
							{capture name="dateFromMonthExtra"}aria-label="{$dateFromMonthLabelEsc}"{/capture}
							{capture name="dateFromDayExtra"}aria-label="{$dateFromDayLabelEsc}"{/capture}
							{assign var=dateFromYearExtra value=$smarty.capture.dateFromYearExtra}
							{assign var=dateFromMonthExtra value=$smarty.capture.dateFromMonthExtra}
							{assign var=dateFromDayExtra value=$smarty.capture.dateFromDayExtra}
							{html_select_date class="col form-control search__select" prefix="dateFrom" time=$dateFrom start_year=$yearStart end_year=$yearEnd year_empty="" month_empty="" day_empty="" field_order="YMD" year_extra=$dateFromYearExtra month_extra=$dateFromMonthExtra day_extra=$dateFromDayExtra}
						</div>
					</div>
					<div class="form-group form-group-date-to">
						<label for="dateToYear">
							{translate key="search.dateTo"}
						</label>
						<div class="form-control-date form-row">
							{capture name="dateToYearLabel"}{translate key="search.dateTo"} {translate key="common.year"}{/capture}
							{capture name="dateToMonthLabel"}{translate key="search.dateTo"} {translate key="common.month"}{/capture}
							{capture name="dateToDayLabel"}{translate key="search.dateTo"} {translate key="common.day"}{/capture}
							{assign var=dateToYearLabelEsc value=$smarty.capture.dateToYearLabel|escape}
							{assign var=dateToMonthLabelEsc value=$smarty.capture.dateToMonthLabel|escape}
							{assign var=dateToDayLabelEsc value=$smarty.capture.dateToDayLabel|escape}
							{capture name="dateToYearExtra"}aria-label="{$dateToYearLabelEsc}"{/capture}
							{capture name="dateToMonthExtra"}aria-label="{$dateToMonthLabelEsc}"{/capture}
							{capture name="dateToDayExtra"}aria-label="{$dateToDayLabelEsc}"{/capture}
							{assign var=dateToYearExtra value=$smarty.capture.dateToYearExtra}
							{assign var=dateToMonthExtra value=$smarty.capture.dateToMonthExtra}
							{assign var=dateToDayExtra value=$smarty.capture.dateToDayExtra}
							{html_select_date class="form-control search__select" prefix="dateTo" time=$dateTo start_year=$yearStart end_year=$yearEnd year_empty="" month_empty="" day_empty="" field_order="YMD" year_extra=$dateToYearExtra month_extra=$dateToMonthExtra day_extra=$dateToDayExtra}
						</div>
					</div>
					{if $searchableContexts}
						<div class="form-group form-group-contexts">
							<label for="searchContext">
								{translate key="search.journal"}
							</label>
							<select class="form-control search__select" name="searchContext" id="searchContext">
								<option></option>
								{foreach from=$searchableContexts item="searchableContext"}
									<option value="{$searchableContext->id}" {if $searchContext == $searchableContext->id}selected{/if}>
										{$searchableContext->name|escape}
									</option>
								{/foreach}
							</select>
						</div>
					{/if}
					{call_hook name="Templates::Search::SearchResults::AdditionalFilters"}
					<div class="form-group form-group-buttons">
						<button class="btn btn-primary" type="submit">{translate key="common.search"}</button>
					</div>
				</form>
			</aside>

			<section class="col-md-8">
				{call_hook name="Templates::Search::SearchResults::PreResults"}

				<h2 class="visually-hidden">{translate key="search.searchResults"}</h2>

				{* Number of results, announced to screen readers *}
				{if !$results->wasEmpty()}
					<div class="visually-hidden" role="status">
						{if $results->count > 1}
							{* Not count=, which looks for a plural form that this key doesn't have *}
							{translate key="search.searchResults.foundPlural" params=["count" => $results->count]}
						{else}
							{translate key="search.searchResults.foundSingle"}
						{/if}
					</div>
				{/if}

				{* Search results, finally! *}
				<div class="search_results">
					{iterate from=results item=result}
						{include file="frontend/objects/article_summary.tpl" article=$result.publishedSubmission journal=$result.journal showDatePublished=true hideGalleys=true}
					{/iterate}
				</div>

				{* No results found *}
				{if $results->wasEmpty()}
					{if $error}
						{include file="frontend/components/notification.tpl" type="error" message=$error|escape}
					{else}
						{include file="frontend/components/notification.tpl" type="notice" messageKey="search.noResults"}
					{/if}

					{* Results pagination *}
				{else}
					<div class="cmp_pagination">
						{page_info iterator=$results}
						{page_links anchor="results" iterator=$results name="search" query=$query searchJournal=$searchJournal authors=$authors title=$title abstract=$abstract galleyFullText=$galleyFullText discipline=$discipline subject=$subject type=$type coverage=$coverage indexTerms=$indexTerms dateFromMonth=$dateFromMonth dateFromDay=$dateFromDay dateFromYear=$dateFromYear dateToMonth=$dateToMonth dateToDay=$dateToDay dateToYear=$dateToYear orderBy=$orderBy orderDir=$orderDir}
					</div>
				{/if}
			</section>

		</div><!-- row -->
	</section>
</main><!-- .page -->

{include file="frontend/components/footer.tpl"}
