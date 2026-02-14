(async function () {
  const res = await fetch('cv.json');
  if (!res.ok) {
    document.getElementById('name').textContent = 'CV data not found';
    return;
  }
  const cv = await res.json();

  document.getElementById('name').textContent = cv.name;
  document.getElementById('title').textContent = cv.title;
  document.getElementById('tagline').textContent = cv.tagline || '';
  document.getElementById('email').href = 'mailto:' + cv.email;
  document.getElementById('email').textContent = cv.email;
  document.getElementById('location').textContent = cv.location || '';
  document.getElementById('bio').textContent = cv.bio || '';

  const linksEl = document.getElementById('links');
  linksEl.innerHTML = (cv.links || [])
    .map((l) => `<a href="${l.url}" target="_blank" rel="noopener">${l.label}</a>`)
    .join('');

  const expEl = document.getElementById('experience');
  expEl.innerHTML = (cv.experience || [])
    .map(
      (e) => `
        <div class="job">
          <h3>${e.role}</h3>
          <div class="company">${e.company}</div>
          <div class="period">${e.period}</div>
          ${e.description ? '<p>' + e.description + '</p>' : ''}
        </div>
      `
    )
    .join('');

  const eduEl = document.getElementById('education');
  eduEl.innerHTML = (cv.education || [])
    .map(
      (e) => `
        <div class="edu">
          <h3>${e.degree}</h3>
          <div class="school">${e.school}</div>
          <div class="period">${e.period}</div>
        </div>
      `
    )
    .join('');

  const skillsEl = document.getElementById('skills');
  skillsEl.innerHTML = (cv.skills || []).map((s) => `<li>${s}</li>`).join('');
})();
