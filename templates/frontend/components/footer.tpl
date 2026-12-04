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
			</div><!-- pkp_structure_main -->

			{* Sidebar: beside the content, or as a row of cards on the homepage *}
			{if empty($isFullWidth) && (!$saffron.isHome || $saffron.show.blocks)}
				{capture assign="sidebarCode"}{call_hook name="Templates::Common::Sidebar"}{/capture}
				{if $sidebarCode}
					<div class="pkp_structure_sidebar left sf-sidebar{if $saffron.isHome} sf-sidebar--home{/if}" role="complementary" aria-label="{translate|escape key="common.navigation.sidebar"}">
						{$sidebarCode}
					</div><!-- pkp_sidebar.left -->
				{/if}
			{/if}
		</div><!-- pkp_structure_content -->

		{* Indexing logos *}
		{if $saffron.logos}
			<section class="sf-logos" aria-label="{translate|escape key="plugins.themes.saffron.indexedIn"}">
				<div class="sf-container">
					<p class="sf-logos__title">{translate key="plugins.themes.saffron.indexedIn"}</p>
					<div class="sf-logos__viewport">
						<div class="sf-logos__track">
							{foreach from=$saffron.logos item=logo}
								<span class="sf-logos__item">
									{if $logo.url}<a href="{$logo.url|escape}" target="_blank" rel="noopener">{/if}
									<img src="{$logo.image|escape}" alt="{$logo.name|escape}" loading="lazy">
									{if $logo.url}</a>{/if}
								</span>
							{/foreach}
							{* Second copy for the endless scroll; hidden from screen readers *}
							{foreach from=$saffron.logos item=logo}
								<span class="sf-logos__item" aria-hidden="true">
									<img src="{$logo.image|escape}" alt="" loading="lazy">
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
				<div class="sf-container sf-footer__grid">
					<div class="sf-footer__about">
						<h2 class="sf-footer__name">
							{if $currentContext}
								{$currentContext->getLocalizedData('acronym')|default:$currentContext->getLocalizedName()|escape}
							{else}
								{$siteTitle|escape|default:$applicationName}
							{/if}
						</h2>
						{if $currentContext}
							<p class="sf-footer__fullname">{$currentContext->getLocalizedName()|escape}</p>
							<ul class="sf-footer__facts">
								{if $saffron.issnText}
									<li><i class="bi bi-upc-scan" aria-hidden="true"></i> {$saffron.issnText|escape}</li>
								{/if}
								{if $currentContext->getData('publisherInstitution')}
									<li><i class="bi bi-building" aria-hidden="true"></i> {$currentContext->getData('publisherInstitution')|escape}</li>
								{/if}
								{if $currentContext->getData('contactEmail')}
									<li><i class="bi bi-envelope" aria-hidden="true"></i> <a href="mailto:{$currentContext->getData('contactEmail')|escape}">{$currentContext->getData('contactEmail')|escape}</a></li>
								{/if}
							</ul>
						{/if}
					</div>

					{if $currentContext}
						<div class="sf-footer__col">
							<h2 class="sf-footer__heading">{translate key="plugins.themes.saffron.footer.journal"}</h2>
							<ul>
								<li><a href="{url page="about"}">{translate key="plugins.themes.saffron.link.about"}</a></li>
								<li><a href="{url page="about" op="editorialTeam"}">{translate key="plugins.themes.saffron.link.editorialTeam"}</a></li>
								<li><a href="{url page="issue" op="current"}">{translate key="plugins.themes.saffron.link.currentIssue"}</a></li>
								<li><a href="{url page="issue" op="archive"}">{translate key="plugins.themes.saffron.link.archives"}</a></li>
								<li><a href="{url page="announcement"}">{translate key="plugins.themes.saffron.link.announcements"}</a></li>
							</ul>
						</div>
						<div class="sf-footer__col">
							<h2 class="sf-footer__heading">{translate key="plugins.themes.saffron.footer.authors"}</h2>
							<ul>
								<li><a href="{url page="about" op="submissions"}">{translate key="plugins.themes.saffron.link.submissions"}</a></li>
								<li><a href="{url page="about" op="submissions" anchor="authorGuidelines"}">{translate key="plugins.themes.saffron.link.guidelines"}</a></li>
								<li><a href="{url page="about" op="submissions" anchor="copyrightNotice"}">{translate key="plugins.themes.saffron.link.copyright"}</a></li>
								<li><a href="{url page="about" op="privacy"}">{translate key="plugins.themes.saffron.link.privacy"}</a></li>
								<li><a href="{url page="about" op="contact"}">{translate key="plugins.themes.saffron.link.contact"}</a></li>
							</ul>
						</div>
					{/if}

					{if $pageFooter}
						<div class="sf-footer__custom pkp_footer_content">
							{$pageFooter}
						</div>
					{/if}
				</div>
			</div>

			<div class="sf-footer__legal">
				<div class="sf-container sf-footer__legal-inner">
					<p class="sf-footer__copyright">
						&copy; {$saffron.year|escape}
						<strong>{if $currentContext}{$currentContext->getLocalizedName()|escape}{else}{$siteTitle|escape|default:$applicationName}{/if}</strong>
					</p>
					<div class="sf-footer__end">
						{if $saffron.social}
							<ul class="sf-social">
								{foreach from=$saffron.social item=link}
									<li><a href="{$link.url|escape}" target="_blank" rel="noopener"><i class="bi bi-{$link.icon|escape}" aria-hidden="true"></i><span class="pkp_screen_reader">{$link.name|escape}</span></a></li>
								{/foreach}
							</ul>
						{/if}
						<div class="sf-footer__brand pkp_brand_footer">
							<a href="{url page="about" op="aboutThisPublishingSystem"}">
								<img alt="{translate key="about.aboutThisPublishingSystem"}" src="{$baseUrl}/{$brandImage}">
							</a>
						</div>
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
