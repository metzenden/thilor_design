import './bootstrap';

// Turbo intercepte les clics sur les liens et les soumissions de formulaire
// internes au site et ne recharge que le contenu qui change (au lieu d'un
// rechargement complet de la page à chaque navigation). Aucune modification
// côté serveur n'est nécessaire : Laravel continue de répondre en HTML
// classique, Turbo se contente d'injecter la réponse.
import '@hotwired/turbo';

import Alpine from 'alpinejs';

window.Alpine = Alpine;

Alpine.start();
