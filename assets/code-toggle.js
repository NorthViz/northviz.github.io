document.addEventListener('DOMContentLoaded', function () {
  document.querySelectorAll('article table').forEach(function (table) {
    if (table.classList.contains('gt_table')) return;
    if (table.parentNode.classList.contains('table-wrap')) return;
    var wrap = document.createElement('div');
    wrap.className = 'table-wrap';
    table.parentNode.insertBefore(wrap, table);
    wrap.appendChild(table);
  });
  document.querySelectorAll('article pre').forEach(function (pre) {
    if (pre.closest('details.code-fold') || pre.closest('.cell-output')) return;
    var code = pre.querySelector('code');
    var isText = code && /language-text/.test(code.className);
    var noun = isText ? 'text' : 'code';
    var wrap = document.createElement('div');
    wrap.className = 'codeblock';
    pre.parentNode.insertBefore(wrap, pre);
    wrap.appendChild(pre);
    var btn = document.createElement('button');
    btn.className = 'codeToggle';
    btn.type = 'button';
    btn.textContent = 'Hide ' + noun;
    btn.setAttribute('aria-expanded', 'true');
    btn.onclick = function () {
      var hidden = pre.style.display === 'none';
      pre.style.display = hidden ? '' : 'none';
      btn.textContent = (hidden ? 'Hide ' : 'Show ') + noun;
      btn.setAttribute('aria-expanded', hidden ? 'true' : 'false');
    };
    wrap.insertBefore(btn, pre);
  });
});
