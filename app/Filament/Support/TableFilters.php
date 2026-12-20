<?php

namespace App\Filament\Support;

use Filament\Forms\Components\DatePicker;
use Filament\Tables\Filters\Filter;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;

/**
 * Filtre "du / au" réutilisable pour les colonnes de date des tableaux du
 * back-office, afin d'éviter de répéter la même logique dans chaque Resource.
 */
class TableFilters
{
    public static function dateRange(string $column, string $label = 'Date'): Filter
    {
        return Filter::make($column.'_range')
            ->label($label)
            ->form([
                DatePicker::make('from')->label('Du')->native(false),
                DatePicker::make('until')->label('Au')->native(false),
            ])
            ->query(function (Builder $query, array $data) use ($column): Builder {
                return $query
                    ->when($data['from'] ?? null, fn (Builder $q, $date) => $q->whereDate($column, '>=', $date))
                    ->when($data['until'] ?? null, fn (Builder $q, $date) => $q->whereDate($column, '<=', $date));
            })
            ->indicateUsing(function (array $data) use ($label): array {
                $indicators = [];

                if ($data['from'] ?? null) {
                    $indicators[] = $label.' à partir du '.Carbon::parse($data['from'])->format('d/m/Y');
                }

                if ($data['until'] ?? null) {
                    $indicators[] = $label.' jusqu\'au '.Carbon::parse($data['until'])->format('d/m/Y');
                }

                return $indicators;
            });
    }
}
