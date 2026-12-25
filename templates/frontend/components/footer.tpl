{**
 * plugins/themes/saffron/templates/frontend/components/footer.tpl
 *
 * Saffron theme: closes the page content, then the sidebar, the indexing
 * logos strip and the site footer.
 *
 * @uses $isFullWidth bool Should this page be displayed without sidebars?
 * @uses $pageFooter string Custom footer content entered in the journal settings
 * @uses $saffron array Data prepared by SaffronThemeTrait::saffronLoadTemplateData()
 *}
			{* saffron.js moves the badges to the top of the article *}
			{if $saffron.badges.crossmark|default:false}
				<div class="sf-crossmark" data-doi="{$saffron.badges.doi|escape}" data-mode="{$saffron.badges.crossmark|escape}" data-label="{translate|escape key="plugins.themes.saffron.crossmark"}" hidden></div>
			{/if}
			{if $saffron.badges.dimensions|default:false}
				<div class="sf-dimensions">
					<span class="__dimensions_badge_embed__" data-doi="{$saffron.badges.doi|escape}" data-style="small_rectangle"{if $saffron.badges.dimensions == 'cited'} data-hide-zero-citations="true"{/if}></span>
					<script async src="https://badge.dimensions.ai/badge.js" charset="utf-8"></script>
				</div>
			{/if}
			{if $saffron.related}
				<section class="sf-related" aria-labelledby="sfRelatedTitle">
					<h2 class="sf-related__title" id="sfRelatedTitle">{translate key="plugins.themes.saffron.relatedArticles"}</h2>
					<ul>
						{foreach from=$saffron.related item=row}
							<li><a href="{url page="article" op="view" path=$row.path}">{$row.title|strip_unsafe_html}</a></li>
						{/foreach}
					</ul>
				</section>
			{/if}
			</div><!-- pkp_structure_main -->

			{* Side rail: the theme's own cards on the homepage, then the OJS sidebar blocks *}
			{assign var="sidebarCode" value=""}
			{if (empty($isFullWidth) && !$saffron.isHome) || ($saffron.isHome && $saffron.show.blocks)}
				{capture assign="sidebarCode"}{call_hook name="Templates::Common::Sidebar"}{/capture}
			{/if}
			{if $saffron.isHome || $sidebarCode|trim || ($saffron.latest && empty($isFullWidth))}
				<div class="pkp_structure_sidebar left sf-sidebar" role="complementary" aria-label="{translate|escape key="common.navigation.sidebar"}">
					{if $saffron.isHome}
						<div class="sf-rail-submit">
							<h2>{translate key="plugins.themes.saffron.footer.authors"}</h2>
							<p><a href="{url page="about" op="submissions"}">{translate key="plugins.themes.saffron.submitPaper"}</a></p>
							<p><a href="{url page="about" op="submissions" anchor="authorGuidelines"}">{translate key="plugins.themes.saffron.link.guidelines"}</a></p>
							{if $saffron.cfpUrl}<p><a href="{$saffron.cfpUrl|escape}">{translate key="plugins.themes.saffron.callForPapers"}</a></p>{/if}
						</div>

						{if $saffron.sinta && ($saffron.sinta.logo || $saffron.sinta.grade)}
							<a class="sf-sinta-badge" href="{if $saffron.sinta.url}{$saffron.sinta.url|escape}{else}{$saffron.sinta.certificateUrl|escape}{/if}" target="_blank" rel="noopener">
								{if $saffron.sinta.logo}
									<img class="sf-sinta-badge__logo" src="{$saffron.sinta.logo|escape}" alt="SINTA">
								{else}
									<span class="sf-sinta-badge__mark" aria-hidden="true">{$saffron.sinta.grade|escape}</span>
								{/if}
								<span class="sf-sinta-badge__text">
									<strong>
										{if $saffron.sinta.grade}
											{translate key="plugins.themes.saffron.sinta.accredited" grade=$saffron.sinta.grade|escape}
										{else}
											{translate key="plugins.themes.saffron.sinta.indexed"}
										{/if}
									</strong>
									{if $saffron.sinta.decree}
										<span>{$saffron.sinta.decree|escape}</span>
									{/if}
								</span>
							</a>
						{/if}

						{if $saffron.show.tiles}
							<nav class="sf-links" aria-labelledby="sfLinksTitle">
								<h2 class="sf-rail-title" id="sfLinksTitle">{translate key="plugins.themes.saffron.section.tiles"}</h2>
								<ul>
									<li><a href="{url page="about" op=$saffron.teamOp}">{translate key="plugins.themes.saffron.link.editorialTeam"}</a></li>
									<li><a href="{url page="issue" op="archive"}">{translate key="plugins.themes.saffron.link.archives"}</a></li>
									{if $saffron.hasAnnouncements}<li><a href="{url page="announcement"}">{translate key="plugins.themes.saffron.link.announcements"}</a></li>{/if}
									<li><a href="{url page="about" op="contact"}">{translate key="plugins.themes.saffron.link.contact"}</a></li>
								</ul>
							</nav>
						{/if}
					{/if}
					{if $saffron.latest}
						<nav class="sf-latest" aria-labelledby="sfLatestTitle">
							<div class="sf-latest__panel">
								<h2 class="sf-latest__title" id="sfLatestTitle">{translate key="plugins.themes.saffron.latestArticles"}</h2>
								<ul>
									{foreach from=$saffron.latest item=row}
										<li><a href="{url page="article" op="view" path=$row.path}">{$row.title|strip_unsafe_html}</a></li>
									{/foreach}
								</ul>
							</div>
							{if $saffron.mostRead}
								<div class="sf-latest__panel">
									<h2 class="sf-latest__title">{translate key="plugins.themes.saffron.mostRead"}</h2>
									<ul>
										{foreach from=$saffron.mostRead item=row}
											<li><a href="{url page="article" op="view" path=$row.path}">{$row.title|strip_unsafe_html}</a></li>
										{/foreach}
									</ul>
								</div>
							{/if}
						</nav>
					{/if}
					{$sidebarCode}
				</div><!-- pkp_sidebar.left -->
			{/if}
		</div><!-- pkp_structure_content -->

		{* Indexing logos *}
		{if $saffron.logos}
			<section class="sf-logos" aria-label="{translate|escape key="plugins.themes.saffron.indexedIn"}">
				<div class="sf-container">
					<p class="sf-logos__title">{translate key="plugins.themes.saffron.indexedIn"}</p>
					<div class="sf-logos__list">
						<div class="sf-logos__track">
							{foreach from=$saffron.logos item=logo}
								<span class="sf-logos__item">
									{if $logo.url}<a href="{$logo.url|escape}" target="_blank" rel="noopener">{/if}
									<img src="{$logo.image|escape}" alt="{$logo.name|escape}" loading="lazy">
									{if $logo.url}</a>{/if}
								</span>
							{/foreach}
						</div>
					</div>
				</div>
			</section>
		{/if}

		<footer class="sf-footer pkp_structure_footer_wrapper" role="contentinfo">
			<a id="pkp_content_footer"></a>

			<div class="sf-footer__main">
				<div class="sf-container">
					<div class="sf-footer__grid">
					{if $currentContext}
						<div class="sf-footer__col">
							<h2 class="pkp_screen_reader">{translate key="plugins.themes.saffron.footer.journal"}</h2>
							<ul>
								<li><a href="{url page="about"}">{translate key="plugins.themes.saffron.link.about"}</a></li>
								<li><a href="{url page="about" op=$saffron.teamOp}">{translate key="plugins.themes.saffron.link.editorialTeam"}</a></li>
								<li><a href="{url page="issue" op="current"}">{translate key="plugins.themes.saffron.link.currentIssue"}</a></li>
								<li><a href="{url page="issue" op="archive"}">{translate key="plugins.themes.saffron.link.archives"}</a></li>
								{if $saffron.hasAnnouncements}<li><a href="{url page="announcement"}">{translate key="plugins.themes.saffron.link.announcements"}</a></li>{/if}
							</ul>
						</div>
						<div class="sf-footer__col">
							<h2 class="pkp_screen_reader">{translate key="plugins.themes.saffron.footer.authors"}</h2>
							<ul>
								<li><a href="{url page="about" op="submissions"}">{translate key="plugins.themes.saffron.link.submissions"}</a></li>
								<li><a href="{url page="about" op="submissions" anchor="authorGuidelines"}">{translate key="plugins.themes.saffron.link.guidelines"}</a></li>
								<li><a href="{url page="about" op="submissions" anchor="copyrightNotice"}">{translate key="plugins.themes.saffron.link.copyright"}</a></li>
								<li><a href="{url page="about" op="privacy"}">{translate key="plugins.themes.saffron.link.privacy"}</a></li>
								<li><a href="{url page="about" op="contact"}">{translate key="plugins.themes.saffron.link.contact"}</a></li>
							</ul>
						</div>
						{if $saffron.social}
							<div class="sf-footer__col">
								<ul>
									{foreach from=$saffron.social item=link}
										<li><a href="{$link.url|escape}" target="_blank" rel="noopener">{$link.name|escape}</a></li>
									{/foreach}
								</ul>
							</div>
						{/if}
					{/if}
						<div class="sf-footer__brandmark">
							{if $currentContext}
								{if $saffron.brand.acronym}<span class="sf-brand__acronym">{$saffron.brand.acronym|escape}</span>{/if}
								<span class="sf-brand__name">{$saffron.brand.name|escape}</span>
							{else}
								<span class="sf-brand__name">{$siteTitle|escape|default:$applicationName}</span>
							{/if}
						</div>
					</div>
					<p class="sf-footer__copyright">
						{if $saffron.issnText}<span>{$saffron.issnText|escape}</span>{/if}
						<span>{translate key="plugins.themes.saffron.copyright"} &copy; {$saffron.year|escape} {if $currentContext}{$currentContext->getData('publisherInstitution')|default:$currentContext->getLocalizedName()|escape}{else}{$siteTitle|escape|default:$applicationName}{/if}</span>
						{if $currentContext && $currentContext->getData('contactEmail')}<a href="mailto:{$currentContext->getData('contactEmail')|escape}">{$currentContext->getData('contactEmail')|escape}</a>{/if}
					</p>
				</div>
			</div>

			<div class="sf-footer__legal">
				<div class="sf-container sf-footer__legal-inner">
					<div class="sf-footer__custom pkp_footer_content">
						{$pageFooter}
					</div>
					<div class="sf-footer__brand pkp_brand_footer">
						<a href="{url page="about" op="aboutThisPublishingSystem"}">
							<img alt="{translate key="about.aboutThisPublishingSystem"}" src="{$baseUrl}/{$brandImage}">
						</a>
					</div>
				</div>
			</div>
		</footer>

		{if $saffron.whatsapp}
			<a class="sf-whatsapp" href="https://wa.me/{$saffron.whatsapp|escape}" target="_blank" rel="noopener">
				<i class="bi bi-whatsapp" aria-hidden="true"></i>
				<span class="pkp_screen_reader">{translate key="plugins.themes.saffron.whatsapp"}</span>
			</a>
		{/if}
		<a href="#headerNavigationContainer" class="sf-to-top">
			<i class="bi bi-arrow-up-short" aria-hidden="true"></i>
			<span class="pkp_screen_reader">{translate key="plugins.themes.saffron.backToTop"}</span>
		</a>

	</div><!-- pkp_structure_page -->

{load_script context="frontend"}

{call_hook name="Templates::Common::Footer::PageFooter"}
</body>
</html>
