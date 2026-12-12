/* ParaBloom admin panel — vanilla JS, same-origin API only. */
(function () {
    'use strict';

    var TOKEN_KEY = 'parabloom_admin_token';
    var PAGE_SIZE = 20;
    var STATUSES = [
        { value: 'RECEIVED', label: 'Reçue' },
        { value: 'PREPARING', label: 'En préparation' },
        { value: 'IN_DELIVERY', label: 'En livraison' },
        { value: 'DELIVERED', label: 'Livrée' },
        { value: 'CANCELLED', label: 'Annulée' }
    ];
    var PAYMENTS = { CARD: 'Carte bancaire', WALLET: 'Portefeuille', COD: 'À la livraison' };

    var state = {
        dashboard: null,
        products: emptyPage(),
        brands: emptyPage(),
        categories: emptyPage(),
        banners: emptyPage(),
        promos: emptyPage(),
        orders: emptyPage(),
        stock: emptyPage(),
        requests: emptyPage(),
        requestStatus: 'PENDING',
        pendingRequests: 0,
        orderFilters: { status: '', q: '' },
        productQuery: '',
        brandQuery: '',
        categoryQuery: '',
        promoQuery: ''
    };
    var els = {};
    var seller = { brand: null, category: null, promo: null, banner: null, order: null, request: null };

    var money = new Intl.NumberFormat('fr-FR', { style: 'currency', currency: 'EUR' });
    var dateFormat = new Intl.DateTimeFormat('fr-FR', { day: '2-digit', month: 'short', year: 'numeric' });
    var dateTimeFormat = new Intl.DateTimeFormat('fr-FR', {
        day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit'
    });

    function emptyPage() {
        return { content: [], page: 0, size: PAGE_SIZE, totalElements: 0, totalPages: 0, hasNext: false, first: true, last: true };
    }

    function $(id) {
        return document.getElementById(id);
    }

    function escapeHtml(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function statusLabel(status) {
        for (var i = 0; i < STATUSES.length; i += 1) {
            if (STATUSES[i].value === status) {
                return STATUSES[i].label;
            }
        }
        return status;
    }

    function toast(message, isError) {
        els.toast.textContent = message;
        els.toast.className = isError ? 'toast error' : 'toast';
        els.toast.hidden = false;
        window.clearTimeout(toast.timer);
        toast.timer = window.setTimeout(function () {
            els.toast.hidden = true;
        }, 3200);
    }

    function token() {
        return window.localStorage.getItem(TOKEN_KEY);
    }

    function handleResponse(response) {
        if (response.status === 401) {
            logout();
            throw new Error('Session expirée, veuillez vous reconnecter.');
        }
        if (response.status === 204) {
            return null;
        }
        return response.json().catch(function () {
            return null;
        }).then(function (data) {
            if (!response.ok) {
                throw new Error((data && data.error) || 'Une erreur est survenue.');
            }
            return data;
        });
    }

    function api(path, options) {
        options = options || {};
        var headers = { 'Content-Type': 'application/json' };
        if (token()) {
            headers.Authorization = 'Bearer ' + token();
        }
        return fetch('/api' + path, {
            method: options.method || 'GET',
            headers: headers,
            body: options.body === undefined ? undefined : JSON.stringify(options.body)
        }).then(handleResponse);
    }

    function upload(path, formData) {
        var headers = {};
        if (token()) {
            headers.Authorization = 'Bearer ' + token();
        }
        return fetch('/api' + path, {
            method: 'POST',
            headers: headers,
            body: formData
        }).then(handleResponse);
    }

    function download(path) {
        var headers = {};
        if (token()) {
            headers.Authorization = 'Bearer ' + token();
        }
        return fetch('/api' + path, { headers: headers }).then(function (response) {
            if (!response.ok) {
                throw new Error("L'export a échoué.");
            }
            return response.blob();
        });
    }

    function pageQuery(page, size, extra) {
        var params = ['page=' + (page || 0), 'size=' + (size || PAGE_SIZE)];
        if (extra) {
            Object.keys(extra).forEach(function (key) {
                if (extra[key] !== '' && extra[key] != null) {
                    params.push(encodeURIComponent(key) + '=' + encodeURIComponent(extra[key]));
                }
            });
        }
        return params.join('&');
    }

    function renderPager(container, page, loadPage) {
        if (!container) {
            return;
        }
        var total = page.totalElements || 0;
        var current = (page.page || 0) + 1;
        var pages = Math.max(page.totalPages || 0, 1);
        container.innerHTML =
            '<span class="pager-info">' + (total === 0 ? 'Aucun résultat' :
                'Page ' + current + ' / ' + pages + ' · ' + total + ' élément' + (total > 1 ? 's' : '')) + '</span>' +
            '<span class="pager-actions">' +
            '<button type="button" class="btn btn-ghost btn-small" data-page="' + ((page.page || 0) - 1) + '"' +
            (page.page <= 0 || total === 0 ? ' disabled' : '') + '>Précédent</button>' +
            '<button type="button" class="btn btn-ghost btn-small" data-page="' + ((page.page || 0) + 1) + '"' +
            (!page.hasNext || total === 0 ? ' disabled' : '') + '>Suivant</button>' +
            '</span>';
        container.onclick = function (event) {
            var button = event.target.closest('button[data-page]');
            if (!button || button.disabled) {
                return;
            }
            loadPage(Number(button.getAttribute('data-page')));
        };
    }

    /* ---------- Authentication ---------- */

    function showLogin() {
        els.loginView.hidden = false;
        els.appView.hidden = true;
        els.loginEmail.focus();
    }

    function showApp(user) {
        els.loginView.hidden = true;
        els.appView.hidden = false;
        els.adminEmail.textContent = user ? user.email : '';
        state.loadedTab = 'dashboard';
        switchTab('dashboard');
        loadDashboard();
    }

    function logout() {
        window.localStorage.removeItem(TOKEN_KEY);
        state.dashboard = null;
        seller = { brand: null, category: null, promo: null, banner: null, order: null };
        showLogin();
    }

    function login(event) {
        event.preventDefault();
        els.loginError.hidden = true;
        els.loginButton.disabled = true;
        els.loginButton.textContent = 'Connexion…';

        api('/auth/login', {
            method: 'POST',
            body: {
                email: els.loginEmail.value.trim(),
                password: els.loginPassword.value
            }
        }).then(function (data) {
            if (!data.user || data.user.role !== 'ADMIN') {
                throw new Error("Ce compte n'a pas les droits d'administration.");
            }
            window.localStorage.setItem(TOKEN_KEY, data.token);
            els.loginPassword.value = '';
            showApp(data.user);
        }).catch(function (error) {
            els.loginError.textContent = error.message;
            els.loginError.hidden = false;
        }).finally(function () {
            els.loginButton.disabled = false;
            els.loginButton.textContent = 'Se connecter';
        });
    }

    function restoreSession() {
        if (!token()) {
            showLogin();
            return;
        }
        api('/users/me').then(function (user) {
            if (user.role !== 'ADMIN') {
                throw new Error('forbidden');
            }
            showApp(user);
        }).catch(function () {
            logout();
        });
    }

    /* ---------- Navigation ---------- */

    var TAB_LOADERS = {};

    function switchTab(name) {
        var tabs = document.querySelectorAll('.tab');
        for (var i = 0; i < tabs.length; i += 1) {
            tabs[i].classList.toggle('active', tabs[i].getAttribute('data-tab') === name);
        }
        ['dashboard', 'products', 'brands', 'categories', 'banners', 'promos', 'orders', 'requests', 'stock']
            .forEach(function (tab) {
                var panel = $('tab-' + tab);
                if (panel) {
                    panel.hidden = tab !== name;
                }
            });
        if (TAB_LOADERS[name] && state.loadedTab !== name) {
            state.loadedTab = name;
            TAB_LOADERS[name]();
        }
    }

    /* ---------- Dashboard ---------- */

    function loadDashboard() {
        return api('/admin/dashboard').then(function (data) {
            state.dashboard = data;
            renderDashboard();
            loadRequestCount();
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderDashboard() {
        var data = state.dashboard;
        if (!data) {
            return;
        }
        els.statSalesToday.textContent = money.format(Number(data.salesToday || 0));
        els.statSalesWeek.textContent = money.format(Number(data.salesWeek || 0));
        els.statSalesMonth.textContent = money.format(Number(data.salesMonth || 0));
        els.statLowStock.textContent = String(data.lowStockCount || 0);
        els.statOrdersToday.textContent = data.ordersToday + ' commande' + (data.ordersToday > 1 ? 's' : '') + " aujourd'hui";
        els.statOrdersWeek.textContent = data.ordersWeek + ' cette semaine';
        els.statOrdersMonth.textContent = data.ordersMonth + ' ce mois';
        els.statProducts.textContent = data.totalProducts + ' produits · ' + data.totalOrders + ' commandes au total';

        var statuses = data.ordersByStatus || {};
        var max = 1;
        Object.keys(statuses).forEach(function (key) {
            max = Math.max(max, Number(statuses[key]));
        });
        els.statusBreakdown.innerHTML = STATUSES.map(function (status) {
            var count = Number(statuses[status.value] || 0);
            var width = Math.round((count / max) * 100);
            return '<div class="status-row">' +
                '<span class="status-name">' + escapeHtml(status.label) + '</span>' +
                '<span class="status-bar"><i style="width:' + width + '%"></i></span>' +
                '<strong>' + count + '</strong>' +
                '</div>';
        }).join('');

        if (!data.topProducts || !data.topProducts.length) {
            els.topProductsBody.innerHTML = '<tr><td colspan="3" class="empty">Aucune vente enregistrée.</td></tr>';
        } else {
            els.topProductsBody.innerHTML = data.topProducts.map(function (product) {
                return '<tr>' +
                    '<td><div class="product-cell"><strong>' + escapeHtml(product.name) + '</strong>' +
                    '<span>' + escapeHtml(product.brand) + '</span></div></td>' +
                    '<td>' + product.quantity + '</td>' +
                    '<td>' + escapeHtml(money.format(Number(product.revenue || 0))) + '</td>' +
                    '</tr>';
            }).join('');
        }

        if (!data.lowStock || !data.lowStock.length) {
            els.lowStockBody.innerHTML = '<tr><td colspan="3" class="empty">Aucun produit en stock faible.</td></tr>';
        } else {
            els.lowStockBody.innerHTML = data.lowStock.map(function (product) {
                return '<tr>' +
                    '<td>' + escapeHtml(product.name) + '</td>' +
                    '<td>' + escapeHtml(product.brand) + '</td>' +
                    '<td class="stock-low">' + product.stock + '</td>' +
                    '</tr>';
            }).join('');
        }

        loadRecentOrders();
    }

    function loadRecentOrders() {
        return api('/admin/orders/page?page=0&size=5').then(function (page) {
            if (!page.content.length) {
                els.recentOrdersBody.innerHTML = '<tr><td colspan="4" class="empty">Aucune commande pour le moment.</td></tr>';
                return;
            }
            els.recentOrdersBody.innerHTML = page.content.map(function (order) {
                return '<tr>' +
                    '<td><strong>' + escapeHtml(order.reference) + '</strong></td>' +
                    '<td>' + escapeHtml(order.customerName) + '</td>' +
                    '<td>' + escapeHtml(money.format(Number(order.total))) + '</td>' +
                    '<td><span class="badge">' + escapeHtml(statusLabel(order.status)) + '</span></td>' +
                    '</tr>';
            }).join('');
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    /* ---------- Products ---------- */

    function loadProducts(page) {
        var query = pageQuery(page, PAGE_SIZE, { q: state.productQuery });
        return api('/admin/products/page?' + query).then(function (data) {
            state.products = data;
            renderProducts();
            renderPager(els.productsPager, data, loadProducts);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderProducts() {
        if (!state.products.content.length) {
            els.productsBody.innerHTML = '<tr><td colspan="7" class="empty">Aucun produit trouvé.</td></tr>';
            return;
        }
        els.productsBody.innerHTML = state.products.content.map(function (product) {
            var stock = Number(product.stock);
            var stockClass = stock > 0 && stock <= 5 ? 'stock-low' : '';
            var badge = stock > 0
                ? '<span class="badge">En stock</span>'
                : '<span class="badge badge-out">Rupture</span>';
            return '<tr>' +
                '<td class="product-cell"><strong>' + escapeHtml(product.name) + '</strong>' +
                '<span>' + escapeHtml(product.brand) + '</span></td>' +
                '<td>' + escapeHtml(product.brand) + '</td>' +
                '<td>' + escapeHtml(product.category) + '</td>' +
                '<td>' + escapeHtml(money.format(Number(product.price))) + '</td>' +
                '<td class="' + stockClass + '">' + stock + '</td>' +
                '<td>' + badge + '</td>' +
                '<td><div class="row-actions">' +
                '<button class="btn btn-ghost btn-small" data-action="stock" data-id="' + product.id + '">Stock</button>' +
                '<button class="btn btn-ghost btn-small" data-action="edit" data-id="' + product.id + '">Modifier</button>' +
                '<button class="btn btn-danger btn-small" data-action="delete" data-id="' + product.id + '">Supprimer</button>' +
                '</div></td>' +
                '</tr>';
        }).join('');
    }

    function findIn(page, id) {
        for (var i = 0; i < page.content.length; i += 1) {
            if (String(page.content[i].id) === String(id)) {
                return page.content[i];
            }
        }
        return null;
    }

    function openProductModal(product) {
        els.productError.hidden = true;
        els.productForm.reset();
        if (product) {
            var variants = product.variants || [];
            els.productModalTitle.textContent = 'Modifier le produit';
            els.productId.value = product.id;
            els.productName.value = product.name || '';
            els.productBrand.value = product.brand || '';
            els.productCategory.value = product.category || 'Visage';
            els.productPrice.value = product.price;
            els.productOldPrice.value = product.oldPrice == null ? '' : product.oldPrice;
            els.productStock.value = product.stock;
            els.productImage.value = product.imageUrl || '';
            els.productDescription.value = product.description || '';
            els.productDescriptionEn.value = product.descriptionEn || '';
            els.productIngredients.value = product.ingredients || '';
            els.productUsage.value = product.usageAdvice || '';
            els.productPrecautions.value = product.precautions || '';
            els.productNeeds.value = (product.needs || []).join(', ');
            els.productVat.value = product.vatRate == null ? 20 : product.vatRate;
            els.productLoyalty.value = product.loyaltyPoints == null ? 0 : product.loyaltyPoints;
            els.productSlug.value = product.slug || '';
            els.productFeatured.checked = Boolean(product.featured);
            els.productNew.checked = Boolean(product.isNew);
            els.productVariants.value = variants.map(function (variant) {
                return [
                    variant.label,
                    variant.price,
                    variant.oldPrice == null ? '' : variant.oldPrice,
                    variant.stock,
                    variant.sku
                ].join(' | ');
            }).join('\n');
        } else {
            els.productModalTitle.textContent = 'Nouveau produit';
            els.productId.value = '';
            els.productPrice.value = '';
            els.productStock.value = '0';
            els.productVat.value = '20';
            els.productLoyalty.value = '0';
        }
        els.productModal.hidden = false;
        els.productName.focus();
    }

    function closeProductModal() {
        els.productModal.hidden = true;
    }

    function parseVariants() {
        var lines = els.productVariants.value.split('\n');
        var variants = [];
        for (var i = 0; i < lines.length; i += 1) {
            var line = lines[i].trim();
            if (!line) {
                continue;
            }
            var parts = line.split('|').map(function (part) { return part.trim(); });
            if (parts.length < 5 || !parts[0] || !parts[4]) {
                throw new Error('Variante invalide ligne ' + (i + 1) + ' : libellé | prix | ancien prix | stock | SKU');
            }
            var price = Number(parts[1]);
            var oldPrice = parts[2] === '' ? null : Number(parts[2]);
            var stock = Number(parts[3]);
            if (!isFinite(price) || price < 0 || !Number.isInteger(stock) || stock < 0 ||
                (oldPrice !== null && (!isFinite(oldPrice) || oldPrice < 0))) {
                throw new Error('Prix ou stock invalide ligne ' + (i + 1) + '.');
            }
            variants.push({
                label: parts[0],
                price: price,
                oldPrice: oldPrice,
                stock: stock,
                sku: parts[4]
            });
        }
        return variants;
    }

    function saveProduct(event) {
        event.preventDefault();
        els.productError.hidden = true;
        var id = els.productId.value;
        var needs = els.productNeeds.value.split(',')
            .map(function (need) { return need.trim(); })
            .filter(function (need) { return need.length > 0; });
        var oldPriceValue = els.productOldPrice.value.trim();
        var payload;
        try {
            payload = {
                name: els.productName.value.trim(),
                brand: els.productBrand.value.trim(),
                category: els.productCategory.value,
                price: Number(els.productPrice.value),
                oldPrice: oldPriceValue === '' ? null : Number(oldPriceValue),
                stock: Number(els.productStock.value),
                description: els.productDescription.value.trim() || null,
                descriptionEn: els.productDescriptionEn.value.trim() || null,
                ingredients: els.productIngredients.value.trim() || null,
                usageAdvice: els.productUsage.value.trim() || null,
                precautions: els.productPrecautions.value.trim() || null,
                imageUrl: els.productImage.value.trim() || null,
                needs: needs,
                vatRate: els.productVat.value === '' ? null : Number(els.productVat.value),
                loyaltyPoints: els.productLoyalty.value === '' ? null : Number(els.productLoyalty.value),
                featured: els.productFeatured.checked,
                isNew: els.productNew.checked,
                slug: els.productSlug.value.trim() || null,
                variants: parseVariants()
            };
        } catch (error) {
            els.productError.textContent = error.message;
            els.productError.hidden = false;
            return;
        }
        var request = id
            ? api('/admin/products/' + id, { method: 'PUT', body: payload })
            : api('/admin/products', { method: 'POST', body: payload });

        request.then(function () {
            closeProductModal();
            toast(id ? 'Produit mis à jour.' : 'Produit créé.');
            return loadProducts(state.products.page);
        }).catch(function (error) {
            els.productError.textContent = error.message;
            els.productError.hidden = false;
        });
    }

    function uploadProductImage() {
        var id = els.productId.value;
        if (!id) {
            toast("Enregistrez d'abord le produit avant d'ajouter une photo.", true);
            return;
        }
        var file = els.productUpload.files[0];
        if (!file) {
            toast('Sélectionnez une image JPEG ou PNG.', true);
            return;
        }
        var formData = new FormData();
        formData.append('file', file);
        if (els.productUploadAlt.value.trim()) {
            formData.append('alt', els.productUploadAlt.value.trim());
        }
        els.uploadProductImage.disabled = true;
        els.uploadProductImage.textContent = 'Envoi…';
        upload('/admin/products/' + id + '/images', formData).then(function (product) {
            els.productUpload.value = '';
            els.productUploadAlt.value = '';
            els.productImage.value = product.imageUrl || '';
            toast('Photo ajoutée au produit.');
            return loadProducts(state.products.page);
        }).catch(function (error) {
            toast(error.message, true);
        }).finally(function () {
            els.uploadProductImage.disabled = false;
            els.uploadProductImage.textContent = 'Téléverser';
        });
    }

    function deleteProduct(id) {
        var product = findIn(state.products, id);
        if (!product || !window.confirm('Supprimer « ' + product.name + ' » ? Cette action est définitive.')) {
            return;
        }
        api('/admin/products/' + id, { method: 'DELETE' }).then(function () {
            toast('Produit supprimé.');
            return loadProducts(state.products.page);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function updateStock(id) {
        var product = findIn(state.products, id);
        if (!product) {
            return;
        }
        var value = window.prompt('Nouveau stock pour « ' + product.name + ' »', String(product.stock));
        if (value === null) {
            return;
        }
        var stock = Number(value);
        if (!Number.isInteger(stock) || stock < 0) {
            toast('Le stock doit être un entier positif ou nul.', true);
            return;
        }
        api('/admin/products/' + id + '/stock', { method: 'PATCH', body: { stock: stock } })
            .then(function () {
                toast('Stock mis à jour.');
                return loadProducts(state.products.page);
            }).catch(function (error) {
                toast(error.message, true);
            });
    }

    /* ---------- Brands / categories ---------- */

    function loadBrands(page) {
        return api('/admin/brands?' + pageQuery(page, PAGE_SIZE, { q: state.brandQuery })).then(function (data) {
            state.brands = data;
            renderEntityTable(els.brandsBody, data.content, 'marque', 'brand', 4);
            renderPager(els.brandsPager, data, loadBrands);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function loadCategories(page) {
        return api('/admin/categories?' + pageQuery(page, PAGE_SIZE, { q: state.categoryQuery })).then(function (data) {
            state.categories = data;
            renderEntityTable(els.categoriesBody, data.content, 'catégorie', 'category', 4);
            renderPager(els.categoriesPager, data, loadCategories);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderEntityTable(body, items, label, kind, columns) {
        if (!items.length) {
            body.innerHTML = '<tr><td colspan="' + columns + '" class="empty">Aucune ' + escapeHtml(label) + '.</td></tr>';
            return;
        }
        body.innerHTML = items.map(function (item) {
            return '<tr data-kind="' + kind + '" data-id="' + item.id + '">' +
                '<td><strong>' + escapeHtml(item.name) + '</strong></td>' +
                '<td>' + escapeHtml(item.slug) + '</td>' +
                '<td>' + escapeHtml(item.description || '—') + '</td>' +
                '<td><div class="row-actions">' +
                '<button class="btn btn-ghost btn-small" data-action="edit-' + kind + '" data-id="' + item.id + '">Modifier</button>' +
                '<button class="btn btn-danger btn-small" data-action="delete-' + kind + '" data-id="' + item.id + '">Supprimer</button>' +
                '</div></td>' +
                '</tr>';
        }).join('');
    }

    function openEntityModal(kind, item) {
        seller[kind] = item || null;
        seller.entityKind = kind;
        els.entityError.hidden = true;
        els.entityForm.reset();
        var isBrand = kind === 'brand';
        els.entityModalTitle.textContent = (item ? 'Modifier la ' : 'Nouvelle ') + (isBrand ? 'marque' : 'catégorie');
        els.entityId.value = item ? item.id : '';
        els.entityName.value = item ? item.name : '';
        els.entitySlug.value = item ? item.slug : '';
        els.entityImage.value = item ? (item.logoUrl || item.imageUrl || '') : '';
        els.entityDescription.value = item ? (item.description || '') : '';
        els.entityImage.parentElement.hidden = false;
        els.entityModal.hidden = false;
        els.entityName.focus();
    }

    function closeEntityModal() {
        els.entityModal.hidden = true;
    }

    function saveEntity(event) {
        event.preventDefault();
        els.entityError.hidden = true;
        var kind = seller.entityKind || 'brand';
        var item = seller[kind];
        var name = els.entityName.value.trim();
        var payload = kind === 'brand'
            ? { name: name, slug: els.entitySlug.value.trim() || null, logoUrl: els.entityImage.value.trim() || null, description: els.entityDescription.value.trim() || null }
            : { name: name, slug: els.entitySlug.value.trim() || null, imageUrl: els.entityImage.value.trim() || null, description: els.entityDescription.value.trim() || null };
        var path = '/admin/' + (kind === 'brand' ? 'brands' : 'categories');
        var request = item
            ? api(path + '/' + item.id, { method: 'PUT', body: payload })
            : api(path, { method: 'POST', body: payload });
        request.then(function () {
            closeEntityModal();
            toast(item ? 'Élément mis à jour.' : 'Élément créé.');
            return kind === 'brand' ? loadBrands(state.brands.page) : loadCategories(state.categories.page);
        }).catch(function (error) {
            els.entityError.textContent = error.message;
            els.entityError.hidden = false;
        });
    }

    function deleteEntity(kind, id) {
        var page = kind === 'brand' ? state.brands : state.categories;
        var item = findIn(page, id);
        if (!item || !window.confirm('Supprimer « ' + item.name + ' » ?')) {
            return;
        }
        var path = '/admin/' + (kind === 'brand' ? 'brands' : 'categories') + '/' + id;
        api(path, { method: 'DELETE' }).then(function () {
            toast('Élément supprimé.');
            return kind === 'brand' ? loadBrands(page.page) : loadCategories(page.page);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    /* ---------- Banners ---------- */

    function loadBanners(page) {
        return api('/admin/banners?' + pageQuery(page, PAGE_SIZE)).then(function (data) {
            state.banners = data;
            renderBanners();
            renderPager(els.bannersPager, data, loadBanners);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderBanners() {
        if (!state.banners.content.length) {
            els.bannersBody.innerHTML = '<tr><td colspan="6" class="empty">Aucune bannière.</td></tr>';
            return;
        }
        els.bannersBody.innerHTML = state.banners.content.map(function (banner) {
            var link = !banner.linkType || banner.linkType === 'none'
                ? '—'
                : escapeHtml(banner.linkType) + ' · ' + escapeHtml(banner.linkValue || '');
            return '<tr>' +
                '<td><img class="banner-thumb" src="' + escapeHtml(banner.imageUrl) + '" alt="' + escapeHtml(banner.title) + '"></td>' +
                '<td><div class="product-cell"><strong>' + escapeHtml(banner.title) + '</strong>' +
                '<span>' + escapeHtml(banner.subtitle || '') + '</span></div></td>' +
                '<td>' + link + '</td>' +
                '<td>' + Number(banner.position || 0) + '</td>' +
                '<td>' + (banner.active ? '<span class="badge">Active</span>' : '<span class="badge badge-out">Inactive</span>') + '</td>' +
                '<td><div class="row-actions">' +
                '<button class="btn btn-ghost btn-small" data-action="toggle-banner" data-id="' + banner.id + '">' +
                (banner.active ? 'Désactiver' : 'Activer') + '</button>' +
                '<button class="btn btn-ghost btn-small" data-action="edit-banner" data-id="' + banner.id + '">Modifier</button>' +
                '<button class="btn btn-danger btn-small" data-action="delete-banner" data-id="' + banner.id + '">Supprimer</button>' +
                '</div></td>' +
                '</tr>';
        }).join('');
    }

    function saveBanner(event) {
        event.preventDefault();
        els.bannerError.hidden = true;
        var file = els.bannerFile.files[0];
        if (!file) {
            els.bannerError.textContent = 'Sélectionnez une image JPEG ou PNG.';
            els.bannerError.hidden = false;
            return;
        }
        var formData = new FormData();
        formData.append('file', file);
        formData.append('title', els.bannerTitle.value.trim());
        if (els.bannerSubtitle.value.trim()) {
            formData.append('subtitle', els.bannerSubtitle.value.trim());
        }
        formData.append('linkType', els.bannerLinkType.value);
        if (els.bannerLinkValue.value.trim()) {
            formData.append('linkValue', els.bannerLinkValue.value.trim());
        }
        formData.append('position', els.bannerPosition.value || '0');
        formData.append('active', els.bannerActive.checked ? 'true' : 'false');
        upload('/admin/banners', formData).then(function () {
            els.bannerForm.reset();
            els.bannerActive.checked = true;
            toast('Bannière téléversée.');
            return loadBanners(0);
        }).catch(function (error) {
            els.bannerError.textContent = error.message;
            els.bannerError.hidden = false;
        });
    }

    function openBannerModal(banner) {
        seller.banner = banner;
        els.bannerEditError.hidden = true;
        els.bannerEditId.value = banner.id;
        els.bannerEditTitle.value = banner.title || '';
        els.bannerEditSubtitle.value = banner.subtitle || '';
        els.bannerEditImage.value = banner.imageUrl || '';
        els.bannerEditLinkType.value = banner.linkType || 'none';
        els.bannerEditLinkValue.value = banner.linkValue || '';
        els.bannerEditPosition.value = banner.position || 0;
        els.bannerEditActive.checked = Boolean(banner.active);
        els.bannerModal.hidden = false;
        els.bannerEditTitle.focus();
    }

    function closeBannerModal() {
        els.bannerModal.hidden = true;
    }

    function saveBannerEdit(event) {
        event.preventDefault();
        els.bannerEditError.hidden = true;
        var banner = seller.banner;
        if (!banner) {
            return;
        }
        var payload = {
            title: els.bannerEditTitle.value.trim(),
            subtitle: els.bannerEditSubtitle.value.trim() || null,
            imageUrl: els.bannerEditImage.value.trim(),
            linkType: els.bannerEditLinkType.value,
            linkValue: els.bannerEditLinkValue.value.trim() || null,
            position: Number(els.bannerEditPosition.value || 0),
            active: els.bannerEditActive.checked
        };
        api('/admin/banners/' + banner.id, { method: 'PUT', body: payload }).then(function () {
            closeBannerModal();
            toast('Bannière mise à jour.');
            return loadBanners(state.banners.page);
        }).catch(function (error) {
            els.bannerEditError.textContent = error.message;
            els.bannerEditError.hidden = false;
        });
    }

    function toggleBanner(id) {
        var banner = findIn(state.banners, id);
        if (!banner) {
            return;
        }
        api('/admin/banners/' + id + '/active?active=' + (!banner.active), { method: 'PATCH' })
            .then(function () {
                toast('Bannière mise à jour.');
                return loadBanners(state.banners.page);
            }).catch(function (error) {
                toast(error.message, true);
            });
    }

    function deleteBanner(id) {
        var banner = findIn(state.banners, id);
        if (!banner || !window.confirm('Supprimer « ' + banner.title + ' » ?')) {
            return;
        }
        api('/admin/banners/' + id, { method: 'DELETE' }).then(function () {
            toast('Bannière supprimée.');
            return loadBanners(state.banners.page);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    /* ---------- Promo codes ---------- */

    function loadPromos(page) {
        return api('/admin/promo-codes?' + pageQuery(page, PAGE_SIZE, { q: state.promoQuery })).then(function (data) {
            state.promos = data;
            renderPromos();
            renderPager(els.promosPager, data, loadPromos);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderPromos() {
        if (!state.promos.content.length) {
            els.promosBody.innerHTML = '<tr><td colspan="6" class="empty">Aucun code promo.</td></tr>';
            return;
        }
        els.promosBody.innerHTML = state.promos.content.map(function (promo) {
            return '<tr>' +
                '<td><strong>' + escapeHtml(promo.code) + '</strong></td>' +
                '<td>' + promo.discountPercent + ' %</td>' +
                '<td>' + (promo.userId ? 'Client #' + promo.userId : 'Tous les clients') + '</td>' +
                '<td>' + (promo.pointsCost || 0) + '</td>' +
                '<td>' + (promo.active ? '<span class="badge">Actif</span>' : '<span class="badge badge-out">Inactif</span>') + '</td>' +
                '<td><div class="row-actions">' +
                '<button class="btn btn-ghost btn-small" data-action="edit-promo" data-id="' + promo.id + '">Modifier</button>' +
                '<button class="btn btn-danger btn-small" data-action="delete-promo" data-id="' + promo.id + '">Supprimer</button>' +
                '</div></td>' +
                '</tr>';
        }).join('');
    }

    function openPromoModal(promo) {
        seller.promo = promo || null;
        els.promoError.hidden = true;
        els.promoForm.reset();
        els.promoModalTitle.textContent = promo ? 'Modifier le code promo' : 'Nouveau code promo';
        els.promoId.value = promo ? promo.id : '';
        els.promoCode.value = promo ? promo.code : '';
        els.promoDiscount.value = promo ? promo.discountPercent : 10;
        els.promoUser.value = promo && promo.userId ? promo.userId : '';
        els.promoPoints.value = promo ? promo.pointsCost : 0;
        els.promoActive.checked = promo ? Boolean(promo.active) : true;
        els.promoModal.hidden = false;
        els.promoCode.focus();
    }

    function closePromoModal() {
        els.promoModal.hidden = true;
    }

    function savePromo(event) {
        event.preventDefault();
        els.promoError.hidden = true;
        var promo = seller.promo;
        var payload = {
            code: els.promoCode.value.trim(),
            discountPercent: Number(els.promoDiscount.value),
            active: els.promoActive.checked,
            userId: els.promoUser.value.trim() === '' ? null : Number(els.promoUser.value),
            pointsCost: els.promoPoints.value.trim() === '' ? 0 : Number(els.promoPoints.value)
        };
        var request = promo
            ? api('/admin/promo-codes/' + promo.id, { method: 'PUT', body: payload })
            : api('/admin/promo-codes', { method: 'POST', body: payload });
        request.then(function () {
            closePromoModal();
            toast(promo ? 'Code promo mis à jour.' : 'Code promo créé.');
            return loadPromos(state.promos.page);
        }).catch(function (error) {
            els.promoError.textContent = error.message;
            els.promoError.hidden = false;
        });
    }

    function deletePromo(id) {
        var promo = findIn(state.promos, id);
        if (!promo || !window.confirm('Supprimer le code « ' + promo.code + ' » ?')) {
            return;
        }
        api('/admin/promo-codes/' + id, { method: 'DELETE' }).then(function () {
            toast('Code promo supprimé.');
            return loadPromos(state.promos.page);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    /* ---------- Forgot-password requests ---------- */

    var REQUEST_STATES = { PENDING: 'En attente', DONE: 'Traitée', DISMISSED: 'Ignorée' };

    function loadRequestCount() {
        return api('/admin/password-requests/pending-count').then(function (data) {
            state.pendingRequests = data.count;
            var tab = document.querySelector('.tab[data-tab="requests"]');
            if (tab) {
                tab.textContent = data.count > 0 ? 'Demandes (' + data.count + ')' : 'Demandes';
            }
        }).catch(function () {
            /* the counter in the tab title is optional */
        });
    }

    function loadRequests(page) {
        return api('/admin/password-requests?' + pageQuery(page, PAGE_SIZE, { status: state.requestStatus })).then(function (data) {
            state.requests = data;
            renderRequests();
            renderPager(els.requestsPager, data, loadRequests);
            return loadRequestCount();
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderRequests() {
        if (!state.requests.content.length) {
            els.requestsBody.innerHTML = '<tr><td colspan="4" class="empty">Aucune demande.</td></tr>';
            return;
        }
        els.requestsBody.innerHTML = state.requests.content.map(function (request) {
            var pending = request.status === 'PENDING';
            var badge = pending ? 'badge badge-warn' : (request.status === 'DONE' ? 'badge' : 'badge badge-out');
            var handled = request.handledAt
                ? '<br><span class="muted">' + escapeHtml(request.handledBy || '') + ' · ' + dateTimeFormat.format(new Date(request.handledAt)) + '</span>'
                : '';
            var actions = '';
            if (pending) {
                actions =
                    '<button class="btn btn-primary btn-small" data-action="reset-request" data-id="' + request.id + '"' +
                    (request.accountActive ? '' : ' disabled') + '>Réinitialiser le mot de passe</button>' +
                    '<button class="btn btn-ghost btn-small" data-action="dismiss-request" data-id="' + request.id + '">Ignorer</button>';
            }
            return '<tr>' +
                '<td><strong>' + escapeHtml(request.userName || 'Compte supprimé') + '</strong><br>' +
                '<span class="muted">' + escapeHtml(request.email) + '</span></td>' +
                '<td>' + dateTimeFormat.format(new Date(request.requestedAt)) +
                (request.requestCount > 1 ? '<br><span class="muted">' + request.requestCount + ' demandes</span>' : '') + '</td>' +
                '<td><span class="' + badge + '">' + escapeHtml(REQUEST_STATES[request.status] || request.status) + '</span>' + handled + '</td>' +
                '<td><div class="row-actions">' + actions + '</div></td>' +
                '</tr>';
        }).join('');
    }

    function openRequestModal(request) {
        seller.request = request || null;
        if (!request) {
            return;
        }
        els.requestError.hidden = true;
        els.requestForm.reset();
        els.requestForm.hidden = false;
        els.requestResult.hidden = true;
        els.requestWho.textContent = (request.userName || 'Client') + ' · ' + request.email;
        els.requestModal.hidden = false;
        els.requestPassword.focus();
    }

    function closeRequestModal() {
        els.requestModal.hidden = true;
        seller.request = null;
    }

    function submitRequestReset(event) {
        event.preventDefault();
        var request = seller.request;
        if (!request) {
            return;
        }
        els.requestError.hidden = true;
        var typed = els.requestPassword.value.trim();
        api('/admin/password-requests/' + request.id + '/reset', {
            method: 'POST',
            body: { newPassword: typed === '' ? null : typed }
        }).then(function (result) {
            els.requestTempPassword.textContent = result.temporaryPassword;
            els.requestForm.hidden = true;
            els.requestResult.hidden = false;
            toast('Mot de passe réinitialisé.');
            return loadRequests(state.requests.page);
        }).catch(function (error) {
            els.requestError.textContent = error.message;
            els.requestError.hidden = false;
        });
    }

    function dismissRequest(id) {
        var request = findIn(state.requests, id);
        if (!request || !window.confirm('Ignorer la demande de ' + request.email + ' ?')) {
            return;
        }
        api('/admin/password-requests/' + id + '/dismiss', { method: 'POST' }).then(function () {
            toast('Demande ignorée.');
            return loadRequests(state.requests.page);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function copyTempPassword() {
        var text = els.requestTempPassword.textContent;
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(text).then(function () {
                toast('Mot de passe copié.');
            }, function () {
                toast('Copie impossible : sélectionnez le texte.', true);
            });
        } else {
            toast('Copie impossible : sélectionnez le texte.', true);
        }
    }

    /* ---------- Orders ---------- */

    function loadOrders(page) {
        var params = pageQuery(page, PAGE_SIZE, {
            status: state.orderFilters.status,
            q: state.orderFilters.q
        });
        return api('/admin/orders/page?' + params).then(function (data) {
            state.orders = data;
            renderOrders();
            renderPager(els.ordersPager, data, loadOrders);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderOrders() {
        if (!state.orders.content.length) {
            els.ordersBody.innerHTML = '<tr><td colspan="7" class="empty">Aucune commande pour le moment.</td></tr>';
            return;
        }
        els.ordersBody.innerHTML = state.orders.content.map(function (order) {
            var mode = order.pickup ? 'Retrait' : (order.deliveryOption || 'Livraison');
            return '<tr>' +
                '<td><strong>' + escapeHtml(order.reference) + '</strong></td>' +
                '<td><div class="product-cell"><strong>' + escapeHtml(order.customerName) + '</strong>' +
                '<span>' + escapeHtml(order.customerEmail) + '</span></div></td>' +
                '<td>' + escapeHtml(dateFormat.format(new Date(order.createdAt))) + '</td>' +
                '<td>' + escapeHtml(mode) + ' · ' + escapeHtml(PAYMENTS[order.paymentMethod] || order.paymentMethod) + '</td>' +
                '<td>' + escapeHtml(money.format(Number(order.total))) + '</td>' +
                '<td><span class="badge">' + escapeHtml(statusLabel(order.status)) + '</span></td>' +
                '<td><div class="row-actions">' +
                '<button class="btn btn-ghost btn-small" data-action="detail" data-id="' + order.id + '">Détail</button>' +
                '</div></td>' +
                '</tr>';
        }).join('');
    }

    function exportOrders() {
        var params = pageQuery(0, 100, { status: state.orderFilters.status, q: state.orderFilters.q });
        download('/admin/orders/export?' + params).then(function (blob) {
            var url = URL.createObjectURL(blob);
            var link = document.createElement('a');
            link.href = url;
            link.download = 'parabloom-commandes.csv';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            URL.revokeObjectURL(url);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function openOrderDetail(id) {
        api('/admin/orders/' + id).then(function (order) {
            seller.order = order;
            els.orderModalTitle.textContent = 'Commande ' + order.reference;
            els.orderDetail.innerHTML = orderDetailHtml(order);
            els.orderModal.hidden = false;
            var notes = $('order-admin-notes');
            if (notes) {
                notes.focus();
            }
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function orderDetailHtml(order) {
        var items = (order.items || []).map(function (item) {
            return '<tr>' +
                '<td>' + escapeHtml(item.productName) + '<span class="muted"> · ' + escapeHtml(item.productSize) + '</span></td>' +
                '<td>' + item.quantity + '</td>' +
                '<td>' + escapeHtml(money.format(Number(item.unitPrice))) + '</td>' +
                '<td>' + escapeHtml(money.format(Number(item.lineTotal))) + '</td>' +
                '</tr>';
        }).join('');
        var shipping = order.shipping
            ? escapeHtml([order.shipping.label, order.shipping.street, order.shipping.city, order.shipping.phone]
                .filter(Boolean).join(', '))
            : (order.pickup ? 'Retrait en point relais' : 'Livraison');
        var statusOptions = STATUSES.map(function (status) {
            return '<option value="' + status.value + '"' +
                (status.value === order.status ? ' selected' : '') + '>' + escapeHtml(status.label) + '</option>';
        }).join('');
        return '<div class="detail-grid">' +
            '<div><span class="detail-label">Client</span><strong>' + escapeHtml(order.customerName) + '</strong>' +
            '<span class="muted">' + escapeHtml(order.customerEmail) + '</span></div>' +
            '<div><span class="detail-label">Date</span><strong>' + escapeHtml(dateTimeFormat.format(new Date(order.createdAt))) + '</strong></div>' +
            '<div><span class="detail-label">Paiement</span><strong>' + escapeHtml(PAYMENTS[order.paymentMethod] || order.paymentMethod) + '</strong></div>' +
            '<div><span class="detail-label">Réception</span><strong>' + shipping + '</strong></div>' +
            '</div>' +
            '<div class="table-wrap detail-table"><table><thead><tr><th>Article</th><th>Qté</th><th>Prix unitaire</th><th>Total</th></tr></thead>' +
            '<tbody>' + (items || '<tr><td colspan="4" class="empty">Aucun article.</td></tr>') + '</tbody></table></div>' +
            '<div class="totals">' +
            '<div><span>Sous-total</span><strong>' + escapeHtml(money.format(Number(order.subtotal))) + '</strong></div>' +
            '<div><span>Remise</span><strong>−' + escapeHtml(money.format(Number(order.discount))) + '</strong></div>' +
            '<div><span>Livraison</span><strong>' + escapeHtml(money.format(Number(order.delivery))) + '</strong></div>' +
            '<div class="total-line"><span>Total</span><strong>' + escapeHtml(money.format(Number(order.total))) + '</strong></div>' +
            '</div>' +
            (order.orderNotes ? '<div class="notes-block"><span class="detail-label">Note du client</span><p>' + escapeHtml(order.orderNotes) + '</p></div>' : '') +
            '<div class="notes-block">' +
            '<label for="order-admin-notes">Notes internes</label>' +
            '<textarea id="order-admin-notes" rows="3" placeholder="Ajouter une note interne…">' + escapeHtml(order.adminNotes || '') + '</textarea>' +
            '<div class="modal-actions"><button type="button" id="save-admin-notes" class="btn btn-ghost btn-small">Enregistrer la note</button></div>' +
            '</div>' +
            '<div class="status-block">' +
            '<label for="order-status-select">Statut</label>' +
            '<div class="toolbar-inline">' +
            '<select id="order-status-select">' + statusOptions + '</select>' +
            '<input id="order-status-note" maxlength="2000" placeholder="Note de changement (facultatif)">' +
            '<button type="button" id="apply-order-status" class="btn btn-primary btn-small">Mettre à jour</button>' +
            '</div></div>';
    }

    function saveAdminNotes() {
        var order = seller.order;
        if (!order) {
            return;
        }
        var notes = $('order-admin-notes').value;
        api('/admin/orders/' + order.id + '/notes', { method: 'PATCH', body: { notes: notes } })
            .then(function (updated) {
                seller.order = updated;
                toast('Note interne enregistrée.');
                return loadOrders(state.orders.page);
            }).catch(function (error) {
                toast(error.message, true);
            });
    }

    function applyOrderStatus() {
        var order = seller.order;
        if (!order) {
            return;
        }
        var status = $('order-status-select').value;
        var note = $('order-status-note').value.trim();
        api('/admin/orders/' + order.id + '/status', {
            method: 'PATCH',
            body: { status: status, note: note || null }
        }).then(function (updated) {
            seller.order = updated;
            els.orderDetail.innerHTML = orderDetailHtml(updated);
            toast('Statut de la commande mis à jour.');
            return loadOrders(state.orders.page);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    /* ---------- Stock audit ---------- */

    function loadStock(page) {
        return api('/admin/stock-audit?' + pageQuery(page, 50)).then(function (data) {
            state.stock = data;
            renderStock();
            renderPager(els.stockPager, data, loadStock);
        }).catch(function (error) {
            toast(error.message, true);
        });
    }

    function renderStock() {
        if (!state.stock.content.length) {
            els.stockBody.innerHTML = '<tr><td colspan="6" class="empty">Aucun mouvement de stock enregistré.</td></tr>';
            return;
        }
        els.stockBody.innerHTML = state.stock.content.map(function (entry) {
            var delta = Number(entry.delta);
            return '<tr>' +
                '<td>' + escapeHtml(dateTimeFormat.format(new Date(entry.createdAt))) + '</td>' +
                '<td>#' + entry.productId + '</td>' +
                '<td>' + (entry.variantId ? '#' + entry.variantId : '—') + '</td>' +
                '<td class="' + (delta < 0 ? 'stock-low' : 'stock-up') + '">' + (delta > 0 ? '+' : '') + delta + '</td>' +
                '<td>' + entry.stockAfter + '</td>' +
                '<td>' + escapeHtml(entry.reason) + '</td>' +
                '</tr>';
        }).join('');
    }

    /* ---------- Events ---------- */

    function cacheElements() {
        els.loginView = $('login-view');
        els.appView = $('app-view');
        els.loginForm = $('login-form');
        els.loginEmail = $('login-email');
        els.loginPassword = $('login-password');
        els.loginError = $('login-error');
        els.loginButton = $('login-button');
        els.logoutButton = $('logout-button');
        els.adminEmail = $('admin-email');
        els.statSalesToday = $('stat-sales-today');
        els.statSalesWeek = $('stat-sales-week');
        els.statSalesMonth = $('stat-sales-month');
        els.statOrdersToday = $('stat-orders-today');
        els.statOrdersWeek = $('stat-orders-week');
        els.statOrdersMonth = $('stat-orders-month');
        els.statProducts = $('stat-products');
        els.statLowStock = $('stat-low-stock');
        els.statusBreakdown = $('status-breakdown');
        els.topProductsBody = $('top-products-body');
        els.lowStockBody = $('low-stock-body');
        els.recentOrdersBody = $('recent-orders-body');

        els.productsBody = $('products-body');
        els.productsPager = $('products-pager');
        els.productSearch = $('product-search');

        els.brandsBody = $('brands-body');
        els.brandsPager = $('brands-pager');
        els.brandSearch = $('brand-search');

        els.categoriesBody = $('categories-body');
        els.categoriesPager = $('categories-pager');
        els.categorySearch = $('category-search');

        els.bannersBody = $('banners-body');
        els.bannersPager = $('banners-pager');

        els.requestsBody = $('requests-body');
        els.requestsPager = $('requests-pager');
        els.requestStatusFilter = $('request-status-filter');
        els.requestModal = $('request-modal');
        els.requestForm = $('request-form');
        els.requestWho = $('request-who');
        els.requestPassword = $('request-password');
        els.requestError = $('request-error');
        els.requestResult = $('request-result');
        els.requestTempPassword = $('request-temp-password');

        els.promosBody = $('promos-body');
        els.promosPager = $('promos-pager');
        els.promoSearch = $('promo-search');

        els.ordersBody = $('orders-body');
        els.ordersPager = $('orders-pager');
        els.orderSearch = $('order-search');
        els.orderStatusFilter = $('order-status-filter');

        els.stockBody = $('stock-body');
        els.stockPager = $('stock-pager');

        els.productModal = $('product-modal');
        els.productForm = $('product-form');
        els.productModalTitle = $('product-modal-title');
        els.productId = $('product-id');
        els.productName = $('product-name');
        els.productBrand = $('product-brand');
        els.productCategory = $('product-category');
        els.productPrice = $('product-price');
        els.productOldPrice = $('product-old-price');
        els.productStock = $('product-stock');
        els.productImage = $('product-image');
        els.productUpload = $('product-upload');
        els.productUploadAlt = $('product-upload-alt');
        els.uploadProductImage = $('upload-product-image');
        els.productDescription = $('product-description');
        els.productDescriptionEn = $('product-description-en');
        els.productIngredients = $('product-ingredients');
        els.productUsage = $('product-usage');
        els.productPrecautions = $('product-precautions');
        els.productNeeds = $('product-needs');
        els.productVat = $('product-vat');
        els.productLoyalty = $('product-loyalty');
        els.productSlug = $('product-slug');
        els.productFeatured = $('product-featured');
        els.productNew = $('product-new');
        els.productVariants = $('product-variants');
        els.productError = $('product-error');

        els.entityModal = $('entity-modal');
        els.entityForm = $('entity-form');
        els.entityModalTitle = $('entity-modal-title');
        els.entityId = $('entity-id');
        els.entityName = $('entity-name');
        els.entitySlug = $('entity-slug');
        els.entityImage = $('entity-image');
        els.entityDescription = $('entity-description');
        els.entityError = $('entity-error');

        els.promoModal = $('promo-modal');
        els.promoForm = $('promo-form');
        els.promoModalTitle = $('promo-modal-title');
        els.promoId = $('promo-id');
        els.promoCode = $('promo-code');
        els.promoDiscount = $('promo-discount');
        els.promoUser = $('promo-user');
        els.promoPoints = $('promo-points');
        els.promoActive = $('promo-active');
        els.promoError = $('promo-error');

        els.bannerModal = $('banner-modal');
        els.bannerEditForm = $('banner-edit-form');
        els.bannerEditId = $('banner-edit-id');
        els.bannerEditTitle = $('banner-edit-title');
        els.bannerEditSubtitle = $('banner-edit-subtitle');
        els.bannerEditImage = $('banner-edit-image');
        els.bannerEditLinkType = $('banner-edit-link-type');
        els.bannerEditLinkValue = $('banner-edit-link-value');
        els.bannerEditPosition = $('banner-edit-position');
        els.bannerEditActive = $('banner-edit-active');
        els.bannerEditError = $('banner-edit-error');

        els.orderModal = $('order-modal');
        els.orderModalTitle = $('order-modal-title');
        els.orderDetail = $('order-detail');

        els.bannerForm = $('banner-form');
        els.bannerFile = $('banner-file');
        els.bannerTitle = $('banner-title');
        els.bannerSubtitle = $('banner-subtitle');
        els.bannerLinkType = $('banner-link-type');
        els.bannerLinkValue = $('banner-link-value');
        els.bannerPosition = $('banner-position');
        els.bannerActive = $('banner-active');
        els.bannerError = $('banner-error');

        els.toast = $('toast');
    }

    function bindModal(modal, close) {
        modal.addEventListener('click', function (event) {
            if (event.target === modal) {
                close();
            }
        });
    }

    function bindEvents() {
        els.loginForm.addEventListener('submit', login);
        els.logoutButton.addEventListener('click', logout);
        $('refresh-button').addEventListener('click', loadDashboard);
        $('new-product-button').addEventListener('click', function () { openProductModal(null); });
        $('close-modal').addEventListener('click', closeProductModal);
        $('cancel-product').addEventListener('click', closeProductModal);
        els.productForm.addEventListener('submit', saveProduct);
        els.uploadProductImage.addEventListener('click', uploadProductImage);

        $('product-search-button').addEventListener('click', function () {
            state.productQuery = els.productSearch.value.trim();
            loadProducts(0);
        });
        els.productSearch.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                state.productQuery = els.productSearch.value.trim();
                loadProducts(0);
            }
        });

        $('new-brand-button').addEventListener('click', function () { openEntityModal('brand', null); });
        $('new-category-button').addEventListener('click', function () { openEntityModal('category', null); });
        $('close-entity-modal').addEventListener('click', closeEntityModal);
        $('cancel-entity').addEventListener('click', closeEntityModal);
        els.entityForm.addEventListener('submit', saveEntity);

        $('brand-search-button').addEventListener('click', function () {
            state.brandQuery = els.brandSearch.value.trim();
            loadBrands(0);
        });
        els.brandSearch.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                state.brandQuery = els.brandSearch.value.trim();
                loadBrands(0);
            }
        });
        $('category-search-button').addEventListener('click', function () {
            state.categoryQuery = els.categorySearch.value.trim();
            loadCategories(0);
        });
        els.categorySearch.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                state.categoryQuery = els.categorySearch.value.trim();
                loadCategories(0);
            }
        });

        els.bannerForm.addEventListener('submit', saveBanner);
        $('close-banner-modal').addEventListener('click', closeBannerModal);
        $('cancel-banner-edit').addEventListener('click', closeBannerModal);
        els.bannerEditForm.addEventListener('submit', saveBannerEdit);

        $('new-promo-button').addEventListener('click', function () { openPromoModal(null); });
        $('close-promo-modal').addEventListener('click', closePromoModal);
        $('cancel-promo').addEventListener('click', closePromoModal);
        els.promoForm.addEventListener('submit', savePromo);
        $('promo-search-button').addEventListener('click', function () {
            state.promoQuery = els.promoSearch.value.trim();
            loadPromos(0);
        });
        els.promoSearch.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                state.promoQuery = els.promoSearch.value.trim();
                loadPromos(0);
            }
        });

        $('order-search-button').addEventListener('click', function () {
            state.orderFilters.q = els.orderSearch.value.trim();
            state.orderFilters.status = els.orderStatusFilter.value;
            loadOrders(0);
        });
        els.orderStatusFilter.addEventListener('change', function () {
            state.orderFilters.q = els.orderSearch.value.trim();
            state.orderFilters.status = els.orderStatusFilter.value;
            loadOrders(0);
        });
        els.orderSearch.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                state.orderFilters.q = els.orderSearch.value.trim();
                state.orderFilters.status = els.orderStatusFilter.value;
                loadOrders(0);
            }
        });
        $('export-orders-button').addEventListener('click', exportOrders);
        $('refresh-stock-button').addEventListener('click', function () { loadStock(0); });

        bindModal(els.productModal, closeProductModal);
        bindModal(els.entityModal, closeEntityModal);
        bindModal(els.promoModal, closePromoModal);
        bindModal(els.requestModal, closeRequestModal);
        $('close-request-modal').addEventListener('click', closeRequestModal);
        $('cancel-request').addEventListener('click', closeRequestModal);
        $('request-done').addEventListener('click', closeRequestModal);
        $('copy-temp-password').addEventListener('click', copyTempPassword);
        $('refresh-requests-button').addEventListener('click', function () { loadRequests(0); });
        els.requestForm.addEventListener('submit', submitRequestReset);
        els.requestStatusFilter.addEventListener('change', function () {
            state.requestStatus = els.requestStatusFilter.value;
            loadRequests(0);
        });
        els.requestsBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action]');
            if (!button || button.disabled) {
                return;
            }
            var id = button.getAttribute('data-id');
            if (button.getAttribute('data-action') === 'reset-request') {
                openRequestModal(findIn(state.requests, id));
            } else {
                dismissRequest(id);
            }
        });
        bindModal(els.bannerModal, closeBannerModal);
        bindModal(els.orderModal, function () { els.orderModal.hidden = true; });
        $('close-order-modal').addEventListener('click', function () { els.orderModal.hidden = true; });

        document.addEventListener('keydown', function (event) {
            if (event.key !== 'Escape') {
                return;
            }
            if (!els.productModal.hidden) {
                closeProductModal();
            } else if (!els.entityModal.hidden) {
                closeEntityModal();
            } else if (!els.requestModal.hidden) {
                closeRequestModal();
            } else if (!els.promoModal.hidden) {
                closePromoModal();
            } else if (!els.bannerModal.hidden) {
                closeBannerModal();
            } else if (!els.orderModal.hidden) {
                els.orderModal.hidden = true;
            }
        });

        var tabs = document.querySelectorAll('.tab');
        for (var i = 0; i < tabs.length; i += 1) {
            tabs[i].addEventListener('click', function () {
                state.loadedTab = null;
                switchTab(this.getAttribute('data-tab'));
            });
        }

        els.productsBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action]');
            if (!button) {
                return;
            }
            var action = button.getAttribute('data-action');
            var id = button.getAttribute('data-id');
            if (action === 'edit') {
                openProductModal(findIn(state.products, id));
            } else if (action === 'delete') {
                deleteProduct(id);
            } else if (action === 'stock') {
                updateStock(id);
            }
        });

        els.brandsBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action]');
            if (!button) {
                return;
            }
            var id = button.getAttribute('data-id');
            if (button.getAttribute('data-action') === 'edit-brand') {
                openEntityModal('brand', findIn(state.brands, id));
            } else {
                deleteEntity('brand', id);
            }
        });

        els.categoriesBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action]');
            if (!button) {
                return;
            }
            var id = button.getAttribute('data-id');
            if (button.getAttribute('data-action') === 'edit-category') {
                openEntityModal('category', findIn(state.categories, id));
            } else {
                deleteEntity('category', id);
            }
        });

        els.bannersBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action]');
            if (!button) {
                return;
            }
            var action = button.getAttribute('data-action');
            var id = button.getAttribute('data-id');
            if (action === 'toggle-banner') {
                toggleBanner(id);
            } else if (action === 'edit-banner') {
                openBannerModal(findIn(state.banners, id));
            } else if (action === 'delete-banner') {
                deleteBanner(id);
            }
        });

        els.promosBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action]');
            if (!button) {
                return;
            }
            var id = button.getAttribute('data-id');
            if (button.getAttribute('data-action') === 'edit-promo') {
                openPromoModal(findIn(state.promos, id));
            } else {
                deletePromo(id);
            }
        });

        els.ordersBody.addEventListener('click', function (event) {
            var button = event.target.closest('button[data-action="detail"]');
            if (button) {
                openOrderDetail(button.getAttribute('data-id'));
            }
        });

        els.orderDetail.addEventListener('click', function (event) {
            if (event.target.id === 'save-admin-notes') {
                saveAdminNotes();
            } else if (event.target.id === 'apply-order-status') {
                applyOrderStatus();
            }
        });
    }

    TAB_LOADERS = {
        dashboard: loadDashboard,
        products: function () { loadProducts(0); },
        brands: function () { loadBrands(0); },
        categories: function () { loadCategories(0); },
        banners: function () { loadBanners(0); },
        promos: function () { loadPromos(0); },
        orders: function () { loadOrders(0); },
        requests: function () { loadRequests(0); },
        stock: function () { loadStock(0); }
    };

    document.addEventListener('DOMContentLoaded', function () {
        cacheElements();
        bindEvents();
        restoreSession();
    });
}());
