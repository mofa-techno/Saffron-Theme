/**
 * Saffron theme for OJS: mobile menu, dropdown toggles, sticky header shadow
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

	ready(function () {
		var header = document.querySelector('.sf-header');
		var nav = document.getElementById('sfNav');
		var toggle = document.querySelector('.sf-nav-toggle');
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
			if (header) {
				header.classList.toggle('is-scrolled', y > 10);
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
