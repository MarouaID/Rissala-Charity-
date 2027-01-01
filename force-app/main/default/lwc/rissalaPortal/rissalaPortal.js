import { LightningElement, api } from 'lwc';
import logo from '@salesforce/resourceUrl/RissalaLogo';

const PAGES = [
    { id: 'home', label: 'Accueil', icon: 'standard:home' },
    { id: 'dossier', label: 'Mon dossier', icon: 'standard:record' },
    { id: 'info', label: 'Mes informations', icon: 'standard:contact' },
    { id: 'contact', label: 'Contact', icon: 'standard:voice_call' }
];

export default class RissalaPortal extends LightningElement {
    @api welcomeTitle = 'Bienvenue chez Rissala Charity';
    @api welcomeText = 'Un espace dédié aux familles que nous accompagnons. Retrouvez ici les informations de votre dossier et restez en contact avec notre association.';
    @api contactEmail = '';
    @api contactPhone = '';
    logoUrl = logo;
    currentPage = 'home';
    menuOpen = false;

    get navigation() {
        return PAGES.map((page) => ({
            ...page,
            current: page.id === this.currentPage ? 'page' : null,
            cssClass: page.id === this.currentPage ? 'nav-link active' : 'nav-link'
        }));
    }

    get cards() {
        return [
            { id: 'dossier', label: 'Mon dossier', icon: 'standard:record', description: 'Retrouvez le suivi de votre dossier.' },
            { id: 'info', label: 'Mes informations', icon: 'standard:contact', description: 'Consultez vos informations personnelles.' },
            { id: 'contact', label: 'Contacter l’association', icon: 'standard:voice_call', description: 'Retrouvez les coordonnées de notre équipe.' }
        ];
    }

    get isHome() { return this.currentPage === 'home'; }
    get isDossier() { return this.currentPage === 'dossier'; }
    get isInfo() { return this.currentPage === 'info'; }
    get isContact() { return this.currentPage === 'contact'; }
    get menuClass() { return this.menuOpen ? 'navigation open' : 'navigation'; }
    get menuExpanded() { return String(this.menuOpen); }
    get emailLink() { return this.contactEmail ? 'mailto:' + this.contactEmail : ''; }
    get phoneLink() { return this.contactPhone ? 'tel:' + this.contactPhone.replace(/[^+0-9]/g, '') : ''; }
    get hasNoContact() { return !this.contactEmail && !this.contactPhone; }

    toggleMenu() { this.menuOpen = !this.menuOpen; }

    navigate(event) {
        const page = event.currentTarget.dataset.page;
        if (PAGES.some((item) => item.id === page)) {
            this.currentPage = page;
            this.menuOpen = false;
            requestAnimationFrame(() => {
                this.template.querySelector('[data-heading]')?.focus();
            });
        }
    }
}