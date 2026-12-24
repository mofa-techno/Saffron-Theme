{**
 * plugins/themes/saffron/templates/frontend/pages/issueArchive.tpl
 *
 * Saffron theme: issue archive, grouped by year.
 *
 * @uses $issues array The published issues on this page
 * @uses $prevPage int The previous page number
 * @uses $nextPage int The next page number
 * @uses $showingStart int The number of the first item on this page
 * @uses $showingEnd int The number of the last item on this page
 * @uses $total int Count of all published issues
 * @uses $saffron array Data prepared by SaffronThemeTrait::saffronLoadTemplateData()
 *}
{capture assign="pageTitle"}
	{if $prevPage}
		{translate key="archive.archivesPageNumber" pageNumber=$prevPage+1}
	{else}
		{translate key="archive.archives"}
	{/if}
{/capture}
{include file="frontend/components/header.tpl" pageTitleTranslated=$pageTitle}

<div class="page page_issue_archive">
	{include file="frontend/components/breadcrumbs.tpl" currentTitle=$pageTitle}
	<h1>{$pageTitle|escape}</h1>

	{if empty($issues)}
		<p>{translate key="current.noCurrentIssueDesc"}</p>
	{else}
		{foreach from=$saffron.archive item=group}
			<section class="sf-archive-year">
				{if $group.year}
					<h2 class="sf-archive-year__title">{$group.year|escape}</h2>
				{/if}
				<ul class="issues_archive">
					{foreach from=$group.issues item=row}
						<li{if !$row.hasCover} class="sf-no-cover"{/if}>
							{if !$row.hasCover}
								<a class="sf-cover-blank" href="{url page="issue" op="view" path=$row.issue->getBestIssueId()}" tabindex="-1" aria-hidden="true">
									<span class="sf-cover-blank__name">{$currentContext->getLocalizedName()|escape}</span>
									<span class="sf-cover-blank__issue">{$row.issue->getIssueSeries()|escape}</span>
								</a>
							{/if}
							{include file="frontend/objects/issue_summary.tpl" issue=$row.issue issueTitle=""}
						</li>
					{/foreach}
				</ul>
			</section>
		{/foreach}

		{assign var="prevUrl" value=""}
		{assign var="nextUrl" value=""}
		{if $prevPage > 1}
			{capture assign="prevUrl"}{url page="issue" op="archive" path=$prevPage}{/capture}
		{elseif $prevPage === 1}
			{capture assign="prevUrl"}{url page="issue" op="archive"}{/capture}
		{/if}
		{if $nextPage}
			{capture assign="nextUrl"}{url page="issue" op="archive" path=$nextPage}{/capture}
		{/if}
		{include
			file="frontend/components/pagination.tpl"
			prevUrl=$prevUrl
			nextUrl=$nextUrl
			showingStart=$showingStart
			showingEnd=$showingEnd
			total=$total
		}
	{/if}
</div>

{include file="frontend/components/footer.tpl"}
