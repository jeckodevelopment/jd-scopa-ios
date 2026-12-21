/* Original vector deck: modern Italian suits and illustrated, reversible courts. */
(function () {
  'use strict';
  const palettes = {
    denari: { ink: '#8e632b', main: '#b88a3c', light: '#efdb9e', dark: '#67513a', accent: '#a74636' },
    coppe: { ink: '#973e38', main: '#ac4942', light: '#e8b6a0', dark: '#613d3a', accent: '#caad64' },
    spade: { ink: '#345c72', main: '#3f6b80', light: '#adc3c8', dark: '#263f51', accent: '#c7a75c' },
    bastoni: { ink: '#46674b', main: '#56765b', light: '#bdc8a2', dark: '#314b40', accent: '#c29b58' }
  };
  const use = (s,x,y,size) => `<use href="#${s}" x="${x-size/2}" y="${y-size/2}" width="${size}" height="${size}"/>`;
  const line = (d,color='#bd9b59',width=.65) => `<path d="${d}" fill="none" stroke="${color}" stroke-width="${width}" stroke-linecap="round" stroke-linejoin="round"/>`;
  function portrait(c) {
    const p=palettes[c.suit], king=c.value===10, knight=c.value===9;
    const clothes = knight
      ? `<path d="M25 77 29 65 40 60h20l11 5 4 12Z" fill="${p.main}"/><path d="M30 65 38 63l4 13H26ZM62 63l8 2 4 11H58Z" fill="${p.light}" stroke="${p.dark}" stroke-width=".65"/><path d="M38 62 50 68l12-6-5 16H43Z" fill="#d3c69f" stroke="${p.dark}" stroke-width=".7"/><path d="m39 66 11 6 11-6M44 75h12" fill="none" stroke="${p.dark}" stroke-width=".8"/><path d="m29 68 8-2m27 0 7 2" stroke="#f9f0db" stroke-width=".7"/>`
      : `<path d="M25 78 28 67 40 60h20l12 7 3 11Z" fill="${p.main}"/><path d="m28 68 12-7 10 17H26Zm32-7 12 7 3 10H50Z" fill="${p.dark}"/><path d="m38 61 5-2 7 9 7-9 5 2-12 17Z" fill="${p.light}"/><path d="m42 63 8 11 8-11" fill="none" stroke="#be9b58" stroke-width="1.3"/>`;
    const neck = `<path d="M45 55v8l5 6 5-6v-8Z" fill="#c49473"/><path d="M45 57q5 5 10 0v4q-5 3-10-1Z" fill="#ae785d"/>`;
    const face = `<path d="M39.5 42q0-11 10.5-11t10.5 11l-1 9q-2 9-9.5 12-7.5-3-9.5-12Z" fill="#e2b28b" stroke="#6d5140" stroke-width=".65"/><path d="M40 43q2-9 5-10l-1 13-2 8-2-3Zm20 0q-1-8-4-10v13l2 8 2-3Z" fill="#c28a65"/><path d="M46 44q4-3 8 0l2 11-5 3-4-4Z" fill="#e9bd97"/><path d="m43 45 4-1m6 0 4 1" stroke="#594438" stroke-width="1.1" stroke-linecap="round"/><path d="m44 47 2 .2m8-.2 2-.2" stroke="#283d3b" stroke-width="1.1"/><path d="m50 47-1 6 3 1" fill="none" stroke="#aa7358" stroke-width=".65"/><path d="m47 57q3-1 6 0" fill="none" stroke="#9d6652" stroke-width=".8"/>`;
    const hair = king
      ? `<path d="M39 43q-3-17 11-16 15-1 12 16l-4-3-2-5q-6 3-12 0l-2 7Z" fill="#4c443b"/><path d="M42 52q2 5 5 4l3 1 3-1q3 1 5-4l-1 9-7 6-7-6Z" fill="#665044"/><path d="m46 58 4 2 4-2m-9 3 5 3 5-3" fill="none" stroke="#ab8265" stroke-width=".65"/>`
      : knight
      ? `<path d="M38 45V36q1-11 12-11t12 11v9l-5-6-2-8-12 5v9Z" fill="${p.light}" stroke="${p.dark}" stroke-width=".8"/><path d="m38 36 12-8 12 8-1 4-11-6-11 6Z" fill="${p.main}"/><path d="M50 26v9" stroke="#f6ead0"/><path d="M49 25q0-13 12-12-7 4-7 13Z" fill="${p.accent}" stroke="${p.dark}" stroke-width=".5"/><path d="M39 42 43 44l-2 10-3-5M61 42l-4 2 2 10 3-5" fill="${p.main}" stroke="${p.dark}" stroke-width=".7"/>`
      : `<path d="M39 44q-4-18 9-18 17-3 14 19l-6-4-1-8q-5 7-13 6l-1 7Z" fill="#504435"/><path d="M41 32q10-14 21-1l-1 4-22 1Z" fill="${p.main}" stroke="${p.dark}" stroke-width=".7"/><path d="M42 33 59 31" stroke="${p.accent}" stroke-width="1.4"/><path d="M55 27q6-11 14-8-8 2-9 10Z" fill="${p.accent}" stroke="${p.dark}" stroke-width=".5"/>`;
    const crown = king ? `<path d="m39 32-2-10 7 5 6-11 6 11 7-5-2 10Z" fill="#d3ac58" stroke="#856833" stroke-width=".8"/><path d="M40 31h20v4H40Z" fill="#e7ce82" stroke="#856833" stroke-width=".7"/><path d="m50 24 2 3-2 3-2-3Z" fill="${p.main}"/><circle cx="39" cy="24" r="1.4" fill="#e7ce82"/><circle cx="61" cy="24" r="1.4" fill="#e7ce82"/>` : '';
    const ornament = king
      ? `<path d="M27 76V44" stroke="#d4b46a" stroke-width="2"/><path d="m27 40 4 5-4 5-4-5Z" fill="#d3ac58" stroke="#856833" stroke-width=".7"/><circle cx="50" cy="72" r="2.5" fill="#d5b366"/><path d="M32 68q3 6 8 6m20 0q5 0 8-6" fill="none" stroke="#be9b58" stroke-width=".8"/>`
      : knight
      ? `<path d="m70 76-2-15 5-4 4 4-2 15Z" fill="${p.main}" stroke="#d5bb75" stroke-width=".8"/><path d="M47 69 53 70l-1-5-3-2-3 2-1 5-2 4h7l3-2-2-2" fill="${p.main}" stroke="${p.dark}" stroke-width=".5"/>`
      : `<path d="M28 77V51" stroke="#ad8750" stroke-width="1.8"/><path d="m28 39 3 7-2 9h-2l-2-9Z" fill="#c0d1cf" stroke="${p.dark}" stroke-width=".6"/><path d="M24 57h8" stroke="#cfae62" stroke-width="1.6"/><path d="M61 64q5 5 8 11" fill="none" stroke="${p.accent}" stroke-width="1.3"/>`;
    return clothes+neck+face+hair+crown+ornament;
  }
  function court(c) {
    const p=palettes[c.suit], top=portrait(c);
    return `<path d="M23 36 34 25h32l11 11v84l-11 11H34l-11-11Z" fill="${p.light}" fill-opacity=".22" stroke="${p.main}" stroke-width=".55"/>
      <path d="M27 39 36 30h28l9 9v78l-9 9H36l-9-9Z" fill="none" stroke="${p.main}" stroke-width=".35" opacity=".55"/>
      <circle cx="50" cy="47" r="19" fill="none" stroke="${p.main}" stroke-width=".5" opacity=".35"/>
      <circle cx="50" cy="109" r="19" fill="none" stroke="${p.main}" stroke-width=".5" opacity=".35"/>
      <g stroke-linejoin="round">${top}<g transform="rotate(180 50 78)">${top}</g></g>
      <path d="m24 75 52 6v3l-52-6Z" fill="${p.main}"/>
      <path d="m25 75 50 6" stroke="${p.accent}" stroke-width=".7"/>
      <circle cx="50" cy="78" r="9.2" fill="#faf5e7" stroke="${p.main}" stroke-width=".7"/>
      ${use(c.suit,50,78,16)}`;
  }
  const layouts = {
    1:[[50,78,49]],
    2:[[50,48,34],[50,108,34]],
    3:[[50,42,28],[50,78,28],[50,114,28]],
    4:[[32,48,29],[68,48,29],[32,108,29],[68,108,29]],
    5:[[31,42,27],[69,42,27],[50,78,29],[31,114,27],[69,114,27]],
    6:[[31,42,27],[69,42,27],[31,78,27],[69,78,27],[31,114,27],[69,114,27]],
    7:[[31,42,27],[69,42,27],[23,78,24],[50,78,27],[77,78,24],[31,114,27],[69,114,27]]
  };
  function cardSVG(c) {
    const p=palettes[c.suit],v=c.value;
    const label=v===1?'ASSO':c.id==='denari-7'?'SETTEBELLO':'';
    const corners=`<text x="10" y="23" fill="${p.ink}" font-family="'Trebuchet MS',Arial,sans-serif" font-size="19" font-weight="700" letter-spacing="-1">${v}</text>${use(c.suit,16,34,12.5)}`;
    let art=v<8?layouts[v].map(([x,y,z])=>use(c.suit,x,y,z)).join(''):court(c);
    if(v===1) art=`<circle cx="50" cy="78" r="32" fill="none" stroke="${p.main}" stroke-opacity=".25" stroke-width=".5"/><path d="m50 41 3 5-3 5-3-5ZM50 105l3 5-3 5-3-5Z" fill="${p.main}" fill-opacity=".4"/>`+art;
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 156" aria-hidden="true"><rect x=".5" y=".5" width="99" height="155" rx="6" fill="#faf6eb" stroke="#d0c6af"/><rect x="4" y="4" width="92" height="148" rx="3" fill="none" stroke="${p.main}" stroke-opacity=".22" stroke-width=".5"/>
      <path d="M32 13h36M32 143h36" stroke="${p.main}" stroke-opacity=".3" stroke-width=".5"/>
      ${corners}<g transform="rotate(180 50 78)">${corners}</g>${art}
      ${label?`<text x="50" y="141" text-anchor="middle" fill="${p.ink}" font-family="'Trebuchet MS',Arial,sans-serif" font-size="5.6" font-weight="600" letter-spacing="1.1">${label}</text>`:''}</svg>`;
  }
  function backSVG() {
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 156" aria-hidden="true"><rect width="100" height="156" rx="5" fill="#933e36"/><rect x="4" y="4" width="92" height="148" rx="3" fill="url(#back-pattern)" stroke="#e0c58a" stroke-width=".8"/>
      <path d="M12 30V12h18m40 0h18v18m0 96v18H70m-40 0H12v-18" fill="none" stroke="#ead7a9" stroke-width="1"/>
      <path d="m50 24 34 54-34 54-34-54Z" fill="#903c35" stroke="#dab777" stroke-width=".8"/><path d="m50 34 27 44-27 44-27-44Z" fill="none" stroke="#dab777" stroke-width=".5"/>
      <circle cx="50" cy="78" r="18" fill="#933e36" stroke="#e0c58a" stroke-width=".7"/><path d="m50 53 2 4-2 4-2-4Zm0 42 2 4-2 4-2-4Z" fill="#e0c58a"/>
      <text x="50" y="84" text-anchor="middle" fill="#f0dbac" font-family="Georgia,serif" font-size="19" font-style="italic">JD</text></svg>`;
  }
  window.JDCardArtwork={cardSVG,backSVG};
})();
