// The button that shows this page in Kante Gold.
document.getElementById('gold-toggle').addEventListener('click', function () {
  var on = document.documentElement.getAttribute('data-kante') !== 'gold';
  var change = function () {
    if (on) document.documentElement.setAttribute('data-kante', 'gold');
    else document.documentElement.removeAttribute('data-kante');
  };
  if (window.Kante && Kante.wipe) Kante.wipe(change);
  else change();
  this.setAttribute('aria-pressed', on ? 'true' : 'false');
});
