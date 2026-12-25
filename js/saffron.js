/**
 * Saffron theme for OJS: mobile menu, dropdown toggles, sticky menu bar shadow
 * and the back-to-top button. No dependencies.
 */
(function () {
	'use strict';

	function ready(fn) {
		if (document.readyState !== 'loading') {
			fn();
		} else {
			document.addEventListener('DOMContentLoaded', fn);
		}
	}

	function childOf(parent, tagName) {
		for (var i = 0; i < parent.children.length; i++) {
			if (parent.children[i].tagName === tagName) {
				return parent.children[i];
			}
		}
		return null;
	}

	/**
	 * Article page. OJS prints the files, dates and citation after the
	 * abstract; this moves them to where readers look for them: a citation
	 * line and toolbar under the authors, and a table of contents on the left.
	 * The template stays the one from OJS, so every OJS version keeps working.
	 */
	function arrangeArticle() {
		var article = document.querySelector('.obj_article_details');
		if (!article) {
			return;
		}
		var body = document.body;
		var main = article.querySelector('.main_entry');
		var details = article.querySelector('.entry_details');
		var title = article.querySelector('.page_title');
		if (!main || !details || !title) {
			return;
		}

		function el(tag, className, text) {
			var node = document.createElement(tag);
			node.className = className || '';
			if (text) {
				node.textContent = text;
			}
			return node;
		}

		var authors = main.querySelector('.item.authors');
		var doi = main.querySelector('.item.doi');
		var issueItem = details.querySelector('.item.issue');
		var issueLink = issueItem && issueItem.querySelector('a.title');
		var published = details.querySelector('.item.published');
		var cover = details.querySelector('.item.cover_image');
		var citation = details.querySelector('.item.citation');
		var galleys = details.querySelectorAll('.item.galleys');
		var abstract = main.querySelector('.item.abstract');
		var keywords = main.querySelector('.item.keywords');

		// Section name, as a tag above the title
		if (issueItem) {
			var subItems = issueItem.querySelectorAll('.sub_item');
			Array.prototype.forEach.call(subItems, function (item) {
				var value = item.querySelector('.value');
				if (value && !value.querySelector('a')) {
					title.parentNode.insertBefore(el('p', 'sf-article-tag', value.textContent.trim()), title);
				}
			});
		}

		// Affiliations stay folded until asked for
		if (authors && authors.querySelector('.affiliation, .orcid, .userGroup')) {
			var notes = el('button', 'sf-author-notes', body.getAttribute('data-label-notes'));
			notes.type = 'button';
			notes.setAttribute('aria-expanded', 'false');
			authors.classList.add('is-folded');
			authors.appendChild(notes);
			notes.addEventListener('click', function () {
				var folded = authors.classList.toggle('is-folded');
				notes.setAttribute('aria-expanded', folded ? 'false' : 'true');
			});
		}

		// Citation line: journal, issue, DOI
		var head = el('div', 'sf-article-head');
		var line = el('p', 'sf-article-cite');
		line.appendChild(el('em', '', body.getAttribute('data-journal')));
		if (issueLink) {
			line.appendChild(document.createTextNode(', '));
			var link = issueLink.cloneNode(true);
			link.textContent = link.textContent.trim();
			line.appendChild(link);
		}
		var doiLink = doi && doi.querySelector('a');
		if (doiLink) {
			line.appendChild(document.createTextNode(', '));
			line.appendChild(doiLink);
			doi.parentNode.removeChild(doi);
		}
		head.appendChild(line);
		if (published) {
			head.appendChild(published);
		}

		// Toolbar: files and "Cite"
		var tools = el('div', 'sf-article-tools');
		Array.prototype.forEach.call(galleys, function (item) {
			tools.appendChild(item);
		});
		if (citation) {
			citation.id = citation.id || 'sf-citation';
			var cite = el('a', 'sf-article-tools__cite');
			cite.href = '#' + citation.id;
			cite.innerHTML = '<i class="bi bi-quote" aria-hidden="true"></i> ';
			cite.appendChild(document.createTextNode(body.getAttribute('data-label-cite')));
			tools.appendChild(cite);
		}
		tools.appendChild(shareMenu(title.textContent.trim()));
		var dimensions = document.querySelector('.sf-dimensions');
		if (dimensions) {
			tools.appendChild(dimensions);
		}
		head.appendChild(tools);
		main.insertBefore(head, authors ? authors.nextSibling : main.firstChild);

		if (abstract && keywords) {
			abstract.appendChild(keywords);
		}

		// Left column: cover and contents
		var side = el('div', 'sf-article-side');
		if (cover) {
			side.appendChild(cover);
		}
		var headings = article.querySelectorAll('.main_entry > .item > .label, .entry_details > .item > .label, .entry_details > .item.citation .sub_item > .label');
		var list = el('ul');
		Array.prototype.forEach.call(headings, function (heading, i) {
			heading.id = heading.id || 'sf-part-' + i;
			var li = el('li');
			var a = el('a', '', heading.textContent.trim());
			a.href = '#' + heading.id;
			li.appendChild(a);
			list.appendChild(li);
		});
		if (list.children.length) {
			var toc = el('nav', 'sf-article-toc');
			var tocTitle = el('h2', '', body.getAttribute('data-label-contents'));
			tocTitle.id = 'sfArticleToc';
			toc.setAttribute('aria-labelledby', tocTitle.id);
			toc.appendChild(tocTitle);
			toc.appendChild(list);
			side.appendChild(toc);
		}
		article.insertBefore(side, article.firstChild);
		article.classList.add('is-arranged');
		addCrossmark(title);
	}

	/**
	 * Crossmark button above the title. In "auto" mode it only appears when
	 * Crossref holds Crossmark data for this DOI, because without that data
	 * the button opens a window that has nothing to say about the article.
	 */
	function addCrossmark(title) {
		var box = document.querySelector('.sf-crossmark');
		if (!box) {
			return;
		}
		title.parentNode.insertBefore(box, title);

		function show() {
			var logos = 'https://crossmark-cdn.crossref.org/widget/v2.0/logos/';
			var button = document.createElement('a');
			button.setAttribute('data-target', 'crossmark');
			button.setAttribute('role', 'button');
			button.tabIndex = 0;
			button.addEventListener('keydown', function (event) {
				if (event.key === 'Enter' || event.key === ' ') {
					event.preventDefault();
					button.click();
				}
			});
			var img = document.createElement('img');
			img.alt = box.getAttribute('data-label');
			img.width = 150;
			img.addEventListener('error', function () {
				if (img.src.indexOf('Color') !== -1) {
					img.src = logos + 'CROSSMARK_BW_horizontal.svg';
				}
			});
			img.src = logos + 'CROSSMARK_Color_horizontal.svg';
			button.appendChild(img);
			box.appendChild(button);
			// Crossref asks that its script is loaded from its own server. It
			// looks for the button as soon as it runs, so it comes after it.
			var script = document.createElement('script');
			script.src = 'https://crossmark-cdn.crossref.org/widget/v2.0/widget.js';
			script.addEventListener('load', function () {
				box.hidden = false;
			});
			document.body.appendChild(script);
		}

		if (box.getAttribute('data-mode') === 'show') {
			show();
		} else if (window.fetch) {
			fetch('https://api.crossref.org/works/' + encodeURIComponent(box.getAttribute('data-doi')))
				.then(function (response) {
					return response.ok ? response.json() : {};
				})
				.then(function (data) {
					if (data.message && data.message['update-policy']) {
						show();
					}
				})
				.catch(function () {});
		}
	}

	/** "Share" menu made of plain links, so no script of those sites is loaded. */
	function shareMenu(title) {
		var body = document.body;
		var url = window.location.href.split('#')[0];
		var u = encodeURIComponent(url);
		var t = encodeURIComponent(title);
		var menu = document.createElement('details');
		menu.className = 'sf-share';
		var summary = document.createElement('summary');
		summary.innerHTML = '<i class="bi bi-share" aria-hidden="true"></i> ';
		summary.appendChild(document.createTextNode(body.getAttribute('data-label-share')));
		menu.appendChild(summary);
		var list = document.createElement('ul');
		menu.appendChild(list);

		function add(icon, label, node) {
			node.innerHTML = '<i class="bi bi-' + icon + '" aria-hidden="true"></i> ';
			var text = document.createElement('span');
			text.textContent = label;
			node.appendChild(text);
			var li = document.createElement('li');
			li.appendChild(node);
			list.appendChild(li);
			return text;
		}

		[
			['whatsapp', 'WhatsApp', 'https://wa.me/?text=' + t + '%20' + u],
			['facebook', 'Facebook', 'https://www.facebook.com/sharer/sharer.php?u=' + u],
			['twitter-x', 'X', 'https://twitter.com/intent/tweet?text=' + t + '&url=' + u],
			['linkedin', 'LinkedIn', 'https://www.linkedin.com/sharing/share-offsite/?url=' + u],
			['envelope', 'Email', 'mailto:?subject=' + t + '&body=' + u]
		].forEach(function (item) {
			var a = document.createElement('a');
			a.href = item[2];
			if (item[2].indexOf('http') === 0) {
				a.target = '_blank';
				a.rel = 'noopener';
			}
			add(item[0], item[1], a);
		});

		// The clipboard only exists on https pages
		if (navigator.clipboard) {
			var copy = document.createElement('button');
			copy.type = 'button';
			var copyText = add('link-45deg', body.getAttribute('data-label-copy'), copy);
			copyText.setAttribute('aria-live', 'polite');
			copy.addEventListener('click', function () {
				navigator.clipboard.writeText(url).then(function () {
					copyText.textContent = body.getAttribute('data-label-copied');
				});
			});
		}

		document.addEventListener('click', function (event) {
			if (!menu.contains(event.target)) {
				menu.open = false;
			}
		});
		menu.addEventListener('keydown', function (event) {
			if (event.key === 'Escape') {
				menu.open = false;
				summary.focus();
			}
		});
		return menu;
	}

	/** "Latest" and "Most read" as tabs. Without scripts both lists are shown. */
	function articleTabs() {
		var nav = document.querySelector('.sf-latest');
		var panels = nav ? nav.querySelectorAll('.sf-latest__panel') : [];
		if (panels.length < 2) {
			return;
		}
		var bar = document.createElement('div');
		bar.className = 'sf-tabs';
		bar.setAttribute('role', 'tablist');
		var tabs = [];

		function select(index, focus) {
			tabs.forEach(function (tab, i) {
				tab.setAttribute('aria-selected', i === index ? 'true' : 'false');
				tab.tabIndex = i === index ? 0 : -1;
				panels[i].hidden = i !== index;
			});
			if (focus) {
				tabs[index].focus();
			}
		}

		Array.prototype.forEach.call(panels, function (panel, i) {
			var heading = panel.querySelector('.sf-latest__title');
			var tab = document.createElement('button');
			tab.type = 'button';
			tab.className = 'sf-tabs__tab';
			tab.id = 'sfArticleTab' + i;
			tab.textContent = heading.textContent.trim();
			tab.setAttribute('role', 'tab');
			tab.setAttribute('aria-controls', 'sfArticlePanel' + i);
			panel.id = 'sfArticlePanel' + i;
			panel.setAttribute('role', 'tabpanel');
			panel.setAttribute('aria-labelledby', tab.id);
			heading.className = 'pkp_screen_reader';
			tab.addEventListener('click', function () {
				select(i);
			});
			tab.addEventListener('keydown', function (event) {
				if (event.key === 'ArrowRight' || event.key === 'ArrowLeft') {
					event.preventDefault();
					select((i + 1) % panels.length, true);
				}
			});
			tabs.push(tab);
			bar.appendChild(tab);
		});
		nav.insertBefore(bar, nav.firstChild);
		select(0);
	}

	/** Leave out covers whose image file is missing. */
	function hideBrokenCovers() {
		var images = document.querySelectorAll('.obj_issue_toc .cover img, .obj_issue_summary .cover img, .obj_article_summary .cover img, .obj_article_details .cover_image img');
		Array.prototype.forEach.call(images, function (img) {
			function hide() {
				var box = img.closest('.cover, .cover_image');
				if (box) {
					box.style.display = 'none';
				}
			}
			if (img.loading !== 'lazy' && img.complete && img.naturalWidth === 0) {
				hide();
			} else {
				img.addEventListener('error', hide);
			}
		});
	}

	ready(function () {
		hideBrokenCovers();
		arrangeArticle();
		articleTabs();

		var header = document.querySelector('.sf-header');
		var nav = document.getElementById('sfNav');
		var toggle = document.querySelector('.sf-nav-toggle');
		var navbar = document.querySelector('.sf-navbar');
		var toTop = document.querySelector('.sf-to-top');
		var label = (nav && nav.getAttribute('data-submenu-label')) || 'Show submenu';
		var openItems = [];

		// Mobile menu
		if (toggle && nav) {
			toggle.addEventListener('click', function () {
				var open = nav.classList.toggle('is-open');
				toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
				var icon = toggle.querySelector('i');
				if (icon) {
					icon.className = open ? 'bi bi-x-lg' : 'bi bi-list';
				}
			});
		}

		// Submenu toggles for menu items that have children
		var items = document.querySelectorAll('.sf-menu > li, .sf-usermenu > li');
		Array.prototype.forEach.call(items, function (li) {
			var submenu = childOf(li, 'UL');
			var link = childOf(li, 'A');
			if (!submenu || !link) {
				return;
			}
			li.classList.add('has-submenu');
			var button = document.createElement('button');
			button.type = 'button';
			button.className = 'sf-sub-toggle';
			button.setAttribute('aria-expanded', 'false');
			button.innerHTML = '<i class="bi bi-chevron-down" aria-hidden="true"></i>'
				+ '<span class="pkp_screen_reader"></span>';
			button.querySelector('span').textContent = label;
			link.insertAdjacentElement('afterend', button);

			// A parent item that only opens its submenu ("#" or empty link)
			var href = link.getAttribute('href') || '';
			var isPlaceholder = href === '' || href === '#' || /#$/.test(href);

			function setOpen(open) {
				li.classList.toggle('is-open', open);
				button.setAttribute('aria-expanded', open ? 'true' : 'false');
				if (open) {
					openItems.forEach(function (other) {
						if (other !== li && !other.contains(li)) {
							other.classList.remove('is-open');
							var b = childOf(other, 'BUTTON');
							if (b) {
								b.setAttribute('aria-expanded', 'false');
							}
						}
					});
					openItems = [li];
				}
			}

			button.addEventListener('click', function (e) {
				e.preventDefault();
				e.stopPropagation();
				setOpen(!li.classList.contains('is-open'));
			});

			if (isPlaceholder) {
				link.addEventListener('click', function (e) {
					e.preventDefault();
					e.stopPropagation();
					setOpen(!li.classList.contains('is-open'));
				});
			}
		});

		function closeAll() {
			openItems.forEach(function (li) {
				li.classList.remove('is-open');
				var b = childOf(li, 'BUTTON');
				if (b) {
					b.setAttribute('aria-expanded', 'false');
				}
			});
			openItems = [];
		}

		document.addEventListener('click', function (e) {
			if (!e.target.closest || !e.target.closest('.has-submenu')) {
				closeAll();
			}
		});

		document.addEventListener('keydown', function (e) {
			if (e.key === 'Escape') {
				closeAll();
				if (nav && nav.classList.contains('is-open') && toggle) {
					toggle.click();
					toggle.focus();
				}
			}
		});

		// Header shadow and back-to-top button
		function onScroll() {
			var y = window.pageYOffset || document.documentElement.scrollTop;
			if (header && navbar) {
				header.classList.toggle('is-scrolled', y > 10 && navbar.getBoundingClientRect().top <= 0);
			}
			if (toTop) {
				toTop.classList.toggle('is-visible', y > 400);
			}
		}
		window.addEventListener('scroll', onScroll, { passive: true });
		onScroll();

		if (toTop) {
			toTop.addEventListener('click', function (e) {
				e.preventDefault();
				window.scrollTo({ top: 0, behavior: 'smooth' });
			});
		}
	});
})();
