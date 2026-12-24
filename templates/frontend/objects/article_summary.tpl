{**
 * plugins/themes/saffron/templates/frontend/objects/article_summary.tpl
 *
 * Saffron theme: one article in a list. Title, authors, citation line,
 * thumbnail, expandable abstract and galley links.
 *
 * Compatible with OJS 3.3 to 3.5; the numbers compared below are the values
 * of the AUTHOR_TOC_*, PUBLISHING_MODE_OPEN and ARTICLE_ACCESS_OPEN constants,
 * which are named differently in each version.
 *
 * @uses $article Submission The article
 * @uses $authorUserGroups Traversable The set of author user groups (OJS 3.4+)
 * @uses $issue Issue The issue being viewed, if any
 * @uses $hasAccess bool Can this user access galleys for this context?
 * @uses $showDatePublished bool Show the date this article was published?
 * @uses $hideGalleys bool Hide the article galleys for this article?
 * @uses $primaryGenreIds array List of file genre ids for primary file types
 * @uses $heading string HTML heading element, default: h2
 *}
{assign var=publication value=$article->getCurrentPublication()}
{assign var=articlePath value=$article->getBestId()}
{if !$heading}
	{assign var="heading" value="h2"}
{/if}
{assign var="showAuthor" value=false}
{assign var="hideAuthor" value=$publication->getData('hideAuthor')|intval}
{if (!$section.hideAuthor && $hideAuthor === 0) || $hideAuthor === 2}
	{assign var="showAuthor" value=true}
{/if}
{capture assign="articleUrl"}{if $journal}{url journal=$journal->getPath() page="article" op="view" path=$articlePath}{else}{url page="article" op="view" path=$articlePath}{/if}{/capture}
{assign var="sfIsOpen" value=false}
{if $currentContext && ($currentContext->getData('publishingMode')|intval === 0 || $publication->getData('accessStatus')|intval === 1)}
	{assign var="sfIsOpen" value=true}
{/if}

{assign var="sfDoi" value=""}
{if $publication->getData('doiObject')}
	{assign var="sfDoi" value=$publication->getData('doiObject')->getData('resolvingUrl')}
{elseif $publication->getData('pub-id::doi')}
	{assign var="sfDoi" value="https://doi.org/"|cat:$publication->getData('pub-id::doi')}
{/if}

<div class="obj_article_summary">
	<{$heading} class="title">
		<a id="article-{$article->getId()}" href="{$articleUrl}">
			{$publication->getLocalizedTitle(null, 'html')|strip_unsafe_html}
			{if $publication->getLocalizedData('subtitle')}
				<span class="subtitle">{$publication->getLocalizedData('subtitle')|strip_unsafe_html}</span>
			{/if}
		</a>
		{if $sfIsOpen}<span class="sf-oa" title="{translate|escape key="plugins.themes.saffron.openAccess"}"><i class="bi bi-unlock" aria-hidden="true"></i><span class="pkp_screen_reader">{translate key="plugins.themes.saffron.openAccess"}</span></span>{/if}
	</{$heading}>

	{if $showAuthor}
		<div class="authors">
			{if $saffron.isOjs33}{$article->getAuthorString()|escape}{else}{$publication->getAuthorString($authorUserGroups)|escape}{/if}
		</div>
	{/if}

	<div class="meta">
		{if $journal}
			<em>{$journal->getLocalizedName()|escape}</em>
		{elseif $currentContext}
			<em>{$currentContext->getLocalizedName()|escape}</em>
		{/if}
		{if $issue && $issue->getId() == $publication->getData('issueId')}
			<span>{$issue->getIssueSeries()|escape}</span>
		{/if}
		{if $publication->getData('pages')}
			<span class="pages">{translate key="plugins.themes.saffron.pages" pages=$publication->getData('pages')|escape}</span>
		{/if}
		{if $showDatePublished && $publication->getData('datePublished')}
			<span class="published">{$publication->getData('datePublished')|date_format:$dateFormatShort}</span>
		{/if}
		{if $sfDoi}
			<span class="doi"><a href="{$sfDoi|escape}">{$sfDoi|escape}</a></span>
		{/if}
	</div>

	{if $publication->getLocalizedData('coverImage')}
		{assign var="coverImage" value=$publication->getLocalizedData('coverImage')}
		<div class="cover">
			<a href="{$articleUrl}" class="file">
				<img src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}" alt="{$coverImage.altText|escape|default:''}" loading="lazy">
			</a>
		</div>
	{/if}

	<div class="sf-article-links">
		{if $publication->getLocalizedData('abstract')}
			<details class="sf-abstract">
				<summary>{translate key="article.abstract"}</summary>
				<div class="sf-abstract__text">{$publication->getLocalizedData('abstract')|strip_unsafe_html}</div>
			</details>
		{/if}
		<a class="sf-article-links__view" href="{$articleUrl}" aria-describedby="article-{$article->getId()}">{translate key="plugins.themes.saffron.viewArticle"}</a>
		{if !$hideGalleys}
			<ul class="galleys_links">
				{foreach from=$publication->getData('galleys') item=galley}
					{if $primaryGenreIds}
						{assign var="file" value=$galley->getFile()}
						{if !$galley->getData('urlRemote') && !($file && in_array($file->getGenreId(), $primaryGenreIds))}
							{continue}
						{/if}
					{/if}
					<li>
						{assign var="hasArticleAccess" value=$hasAccess}
						{if $sfIsOpen}
							{assign var="hasArticleAccess" value=1}
						{/if}
						{assign var="id" value="article-{$article->getId()}-galley-{$galley->getId()}"}
						{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication id=$id labelledBy="{$id} article-{$article->getId()}" hasAccess=$hasArticleAccess purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
					</li>
				{/foreach}
			</ul>
		{/if}
	</div>

	{call_hook name="Templates::Issue::Issue::Article"}
</div>
