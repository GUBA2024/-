<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class LawyerProfile extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'city',
        'bio',
        'years_experience',
        'phone',
        'whatsapp',
        'show_contact_after_accept',
    ];

    protected function casts(): array
    {
        return [
            'show_contact_after_accept' => 'boolean',
            'years_experience' => 'integer',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
