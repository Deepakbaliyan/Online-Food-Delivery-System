document.addEventListener('DOMContentLoaded', function() {

    var toastContainer = document.getElementById('toast-container');
    if (toastContainer) {
        setTimeout(function() {
            toastContainer.style.transition = 'opacity 0.5s';
            toastContainer.style.opacity = '0';
            setTimeout(function() { toastContainer.remove(); }, 500);
        }, 4000);
    }

    var quantityInputs = document.querySelectorAll('.quantity-input');
    quantityInputs.forEach(function(input) {
        var minusBtn = input.parentElement.querySelector('.qty-minus');
        var plusBtn = input.parentElement.querySelector('.qty-plus');
        if (minusBtn) {
            minusBtn.addEventListener('click', function() {
                var val = parseInt(input.value) || 0;
                if (val > 1) input.value = val - 1;
                input.dispatchEvent(new Event('change'));
            });
        }
        if (plusBtn) {
            plusBtn.addEventListener('click', function() {
                var val = parseInt(input.value) || 0;
                input.value = val + 1;
                input.dispatchEvent(new Event('change'));
            });
        }
    });

    var autoForms = document.querySelectorAll('[data-auto-submit]');
    autoForms.forEach(function(el) {
        el.addEventListener('change', function() {
            this.closest('form').submit();
        });
    });

    var deleteBtns = document.querySelectorAll('[data-confirm]');
    deleteBtns.forEach(function(btn) {
        btn.addEventListener('click', function(e) {
            if (!confirm(this.dataset.confirm || 'Are you sure?')) {
                e.preventDefault();
            }
        });
    });

    var tooltipTriggers = document.querySelectorAll('[data-tooltip]');
    tooltipTriggers.forEach(function(el) {
        el.addEventListener('mouseenter', function() {
            var tip = document.createElement('div');
            tip.className = 'tooltip-box';
            tip.textContent = this.dataset.tooltip;
            tip.style.cssText = 'position:absolute;background:#333;color:#fff;padding:4px 10px;border-radius:6px;font-size:12px;white-space:nowrap;z-index:9999;';
            var rect = this.getBoundingClientRect();
            tip.style.top = (rect.top - 30) + 'px';
            tip.style.left = (rect.left + rect.width/2 - 40) + 'px';
            document.body.appendChild(tip);
            this._tooltip = tip;
        });
        el.addEventListener('mouseleave', function() {
            if (this._tooltip) { this._tooltip.remove(); this._tooltip = null; }
        });
    });

    var tabLinks = document.querySelectorAll('.tab-link');
    tabLinks.forEach(function(link) {
        link.addEventListener('click', function(e) {
            e.preventDefault();
            var target = this.dataset.tab;
            document.querySelectorAll('.tab-pane').forEach(function(p) { p.classList.remove('active'); });
            document.querySelectorAll('.tab-link').forEach(function(l) { l.classList.remove('active'); });
            this.classList.add('active');
            var pane = document.getElementById(target);
            if (pane) pane.classList.add('active');
        });
    });

    var priceRange = document.getElementById('priceRange');
    if (priceRange) {
        var priceValue = document.getElementById('priceValue');
        priceRange.addEventListener('input', function() {
            if (priceValue) priceValue.textContent = '\u20B9' + this.value;
        });
    }

    console.log('%c FoodieExpress \ud83c\udf7d\ufe0f', 'font-size:24px;font-weight:bold;color:#FF6B35;');
    console.log('%c Online Food Delivery System', 'font-size:14px;color:#004E89;');
});
