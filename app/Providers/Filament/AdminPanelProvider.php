<?php

namespace App\Providers\Filament;

use App\Filament\Pages\Dashboard;
use Filament\Http\Middleware\Authenticate;
use Filament\Http\Middleware\AuthenticateSession;
use Filament\Http\Middleware\DisableBladeIconComponents;
use Filament\Http\Middleware\DispatchServingFilamentEvent;
use Filament\Panel;
use Filament\PanelProvider;
use Filament\Support\Colors\Color;
use Filament\View\PanelsRenderHook;
use Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse;
use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\VerifyCsrfToken;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Illuminate\Session\Middleware\StartSession;
use Illuminate\View\Middleware\ShareErrorsFromSession;

class AdminPanelProvider extends PanelProvider
{
    public function panel(Panel $panel): Panel
    {
        return $panel
            ->default()
            ->id('admin')
            ->path('admin')
            ->login()
            // Mode SPA de Filament : navigue entre les pages du back-office via
            // Livewire (wire:navigate) au lieu d'un rechargement complet à
            // chaque clic sur un lien du menu.
            ->spa()
            // Couleur d'accent officielle de la charte (chocolat), au lieu de
            // l'ambre par défaut de Filament — cohérent avec les boutons et
            // liens actifs de la boutique publique.
            ->colors([
                'primary' => Color::hex('#3A2A22'),
            ])
            ->darkMode()
            ->brandLogo(fn () => asset('images/brand/thilor-design-navy.png'))
            ->brandLogoHeight('2rem')
            // Le logo fourni est en encre foncée, illisible sur fond sombre —
            // en mode sombre, le nom de la marque s'affiche en texte clair
            // plutôt que d'utiliser un fichier logo recréé pour l'occasion.
            ->darkModeBrandLogo(fn () => new \Illuminate\Support\HtmlString(
                '<span style="font-family:Montserrat,ui-sans-serif,sans-serif;font-weight:700;'
                .'font-size:1.125rem;letter-spacing:0.02em;color:#F4F0E8;">THILOR DESIGN</span>'
            ))
            ->renderHook(
                PanelsRenderHook::STYLES_AFTER,
                fn (): string => view('filament.render-hooks.admin-theme-styles')->render(),
            )
            ->discoverResources(in: app_path('Filament/Resources'), for: 'App\\Filament\\Resources')
            ->discoverPages(in: app_path('Filament/Pages'), for: 'App\\Filament\\Pages')
            ->pages([
                Dashboard::class,
            ])
            // Les widgets du tableau de bord (statistiques, courbe, tableaux)
            // sont déjà découverts automatiquement depuis app/Filament/Widgets.
            // Les widgets par défaut de Filament (bloc "Bonjour" avec le nom
            // de l'utilisateur, bloc "filament vX.X / Documentation / GitHub")
            // sont volontairement exclus — ce sont des widgets de démo, pas
            // adaptés à un tableau de bord de production.
            ->discoverWidgets(in: app_path('Filament/Widgets'), for: 'App\\Filament\\Widgets')
            ->middleware([
                EncryptCookies::class,
                AddQueuedCookiesToResponse::class,
                StartSession::class,
                AuthenticateSession::class,
                ShareErrorsFromSession::class,
                VerifyCsrfToken::class,
                SubstituteBindings::class,
                DisableBladeIconComponents::class,
                DispatchServingFilamentEvent::class,
            ])
            ->authMiddleware([
                Authenticate::class,
            ]);
    }
}
