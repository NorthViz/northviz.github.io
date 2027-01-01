document.addEventListener('DOMContentLoaded', function () {
  document.querySelectorAll('article pre').forEach(function (pre) {
    var wrap = document.createElement('div');
    wrap.className = 'codeblock';
    pre.parentNode.insertBefore(wrap, pre);
    wrap.appendChild(pre);
    var btn = document.createElement('button');
    btn.className = 'codeToggle';
    btn.type = 'button';
    btn.textContent = 'Hide code';
    btn.setAttribute('aria-expanded', 'true');
    btn.onclick = function () {
      var hidden = pre.style.display === 'none';
      pre.style.display = hidden ? '' : 'none';
      btn.textContent = hidden ? 'Hide code' : 'Show code';
      btn.setAttribute('aria-expanded', hidden ? 'true' : 'false');
    };
    wrap.insertBefore(btn, pre);
  });
});
