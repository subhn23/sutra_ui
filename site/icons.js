// Small line icons for the site, drawn on a 24px grid in the current text colour.
const paths = {
  home: 'M3 11l9-8 9 8M5 9.5V21h14V9.5',
  blocks: 'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z',
  phone: 'M7 2h10v20H7zM11 18h2',
  info: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 11v6M12 7v.5',
  code: 'M8 7l-5 5 5 5M16 7l5 5-5 5',
  auto: 'M3 4h18v12H3zM8 21h8M12 16v5',
  light: 'M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.5 1.5M17.5 17.5L19 19M5 19l1.5-1.5M17.5 6.5L19 5',
  dark: 'M21 13A9 9 0 1 1 11 3a7 7 0 0 0 10 10z',
  play: 'M7 4l13 8-13 8z',
  download: 'M12 3v12M7 10l5 5 5-5M4 21h16',
  terminal: 'M4 6l6 6-6 6M12 19h8',
};

export const icon = (name) =>
  `<svg class="icon" viewBox="0 0 24 24" aria-hidden="true"><path d="${paths[name]}"/></svg>`;

// Fills any <span data-icon="name"> in the page.
for (const slot of document.querySelectorAll('[data-icon]')) slot.outerHTML = icon(slot.dataset.icon);
