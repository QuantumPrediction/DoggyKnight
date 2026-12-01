'use strict';

function createSpellReplay(panel, link) {
  const video = panel.querySelector('video');
  const buttons = Array.from(panel.querySelectorAll('[data-spell]'));
  const caption = panel.querySelector('#spell-caption');
  const notes = {
    mirrors: '兩道圓印標出分身即將現身的位置。每具鏡像只要擊中一次就會消散。',
    moon: '細線標出光束的起點，扇形標出月光將要掃過的範圍。移到扇面外避開掃射。'
  };
  let selected = null;

  function select(spell) {
    if (selected === spell) return;
    video.pause();
    selected = spell;
    for (const button of buttons) {
      button.setAttribute('aria-pressed', String(button.dataset.spell === spell));
    }
    video.poster = spell + '.webp';
    video.src = spell + '.mp4';
    caption.textContent = notes[spell];
  }

  for (const button of buttons) {
    button.addEventListener('click', () => select(button.dataset.spell));
  }
  return {
    show(atTower) {
      panel.hidden = link.hidden = !atTower;
      if (atTower) {
        select(selected || 'mirrors');
      } else if (selected) {
        video.pause();
        video.removeAttribute('src');
        video.removeAttribute('poster');
        video.load();
        selected = null;
      }
    }
  };
}
