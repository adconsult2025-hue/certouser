const sections = document.querySelectorAll('.dashboard-section');
const navButtons = document.querySelectorAll('.nav-item');
const cards = document.querySelectorAll('.card');
const loginToggle = document.getElementById('loginToggle');
const userRoleLabel = document.getElementById('userRole');

const ROLES = {
  SUPERADMIN: 'superadmin',
  ADMIN: 'admin',
  PARTNER: 'partner',
  PRODUCER: 'producer',
  PROSUMER: 'prosumer',
  CONSUMER: 'consumer',
  INVESTOR: 'investor',
  GUEST: 'guest'
};

const roleScopes = {
  [ROLES.SUPERADMIN]: ['overview', 'crm', 'cer', 'patrimoni', 'plants', 'contracts', 'docs', 'simulations', 'ristru', 'franchising', 'admin'],
  [ROLES.ADMIN]: ['overview', 'crm', 'cer', 'patrimoni', 'plants', 'contracts', 'docs', 'simulations', 'ristru', 'franchising'],
  [ROLES.PARTNER]: ['overview', 'crm', 'cer', 'patrimoni', 'plants', 'contracts', 'docs', 'franchising'],
  [ROLES.PRODUCER]: ['overview', 'cer', 'plants', 'contracts', 'docs'],
  [ROLES.PROSUMER]: ['overview', 'cer', 'consumi'],
  [ROLES.CONSUMER]: ['overview', 'cer'],
  [ROLES.INVESTOR]: ['overview', 'patrimoni', 'simulations'],
  [ROLES.GUEST]: ['overview']
};

let currentRole = ROLES.GUEST;

function setActiveSection(sectionId) {
  sections.forEach(section => {
    section.classList.toggle('active', section.id === sectionId);
  });

  navButtons.forEach(button => {
    button.classList.toggle('active', button.dataset.section === sectionId);
  });
}

function applyRolePermissions(role) {
  const allowedSections = new Set(roleScopes[role] || []);

  navButtons.forEach(button => {
    const canAccess = allowedSections.has(button.dataset.section);
    button.disabled = !canAccess;
    button.style.opacity = canAccess ? '1' : '0.35';
    if (!canAccess && button.classList.contains('active')) {
      setActiveSection('overview');
    }
  });

  cards.forEach(card => {
    const canAccess = allowedSections.has(card.dataset.section);
    card.setAttribute('aria-disabled', !canAccess);
    card.style.pointerEvents = canAccess ? 'auto' : 'none';
    card.style.opacity = canAccess ? '1' : '0.3';
  });

  userRoleLabel.textContent = `Ruolo: ${role}`;
}

function handleNavigation(event) {
  const { section } = event.target.dataset;
  if (!section) return;
  const allowedSections = roleScopes[currentRole] || [];
  if (!allowedSections.includes(section)) return;
  setActiveSection(section);
}

navButtons.forEach(button => button.addEventListener('click', handleNavigation));

document.querySelectorAll('.card').forEach(card => {
  card.addEventListener('click', event => {
    event.preventDefault();
    const targetSection = card.dataset.section;
    if (!targetSection) return;
    const allowedSections = roleScopes[currentRole] || [];
    if (!allowedSections.includes(targetSection)) return;
    setActiveSection(targetSection);
  });
});

loginToggle.addEventListener('click', () => {
  const nextRoleSequence = [
    ROLES.GUEST,
    ROLES.SUPERADMIN,
    ROLES.ADMIN,
    ROLES.PARTNER,
    ROLES.PRODUCER,
    ROLES.PROSUMER,
    ROLES.CONSUMER,
    ROLES.INVESTOR
  ];
  const currentIndex = nextRoleSequence.indexOf(currentRole);
  const nextIndex = (currentIndex + 1) % nextRoleSequence.length;
  currentRole = nextRoleSequence[nextIndex];
  applyRolePermissions(currentRole);
});

applyRolePermissions(currentRole);
setActiveSection('overview');

// TODO: integrare autenticazione reale con SSO/JWT esterno.
// TODO: integrare caricamento dinamico dei moduli da /modules/*.
