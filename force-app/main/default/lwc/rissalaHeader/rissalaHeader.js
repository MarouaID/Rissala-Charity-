import { LightningElement, api } from 'lwc';
import logo from '@salesforce/resourceUrl/RissalaLogo';
const PAGES = [
    { id: 'home', label: 'Accueil' },
    { id: 'beneficiaires', label: 'Bénéficiaires' },
    { id: 'orphelins', label: 'Orphelins' },
    { id: 'visites', label: 'Visites' }
];
export default class RissalaHeader extends LightningElement {
    @api currentPage = 'home';
    logoUrl = logo;
    menuOpen = false;
    get navigation() {
        return PAGES.map(page => ({
            ...page,
            current: page.id === this.currentPage ? 'page' : null,
            cssClass: page.id === this.currentPage ? 'nav-link active' : 'nav-link'
        }));
    }
    get menuClass() { return this.menuOpen ? 'navigation open' : 'navigation'; }
    get menuExpanded() { return String(this.menuOpen); }
    toggleMenu() { this.menuOpen = !this.menuOpen; }
    navigate(event) {
        this.menuOpen = false;
        this.dispatchEvent(new CustomEvent('navigate', { detail: { page: event.currentTarget.dataset.page } }));
    }
}
