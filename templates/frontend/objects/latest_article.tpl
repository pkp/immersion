{**
 * templates/frontend/objects/latest_article.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief The journal's most recently published articles, for the homepage
 *
 * @uses $articles LengthAwarePaginator Published articles, newest first
 * @uses $heading string HTML heading element, default: h2
 *}
<section class="latest-articles">
	<div class="container">
		<header class="row issue-section__header">
			<{$heading|default:"h2"} class="col-md-6 col-lg-3 issue-section__title">
				{translate key="submissions.published.latest"}
			</{$heading|default:"h2"}>
		</header>
		<div class="row">
			<div class="col-12">
				<ol class="issue-section__toc">
					{foreach from=$articles item=article}
						<li class="issue-section__toc-item">
							{include file="frontend/objects/article_summary.tpl"}
						</li>
					{/foreach}
				</ol>
			</div>
		</div>
		<div class="row">
			<div class="col-md-8 offset-md-4">
				<div class="cmp_pagination">
					{page_info iterator=$articles}
					{page_links iterator=$articles name="publishedPublications"}
				</div>
			</div>
		</div>
	</div>
</section>
