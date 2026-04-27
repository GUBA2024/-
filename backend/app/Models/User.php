<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function profile()
    {
        return $this->hasOne(LawyerProfile::class);
    }

    public function createdRequests()
    {
        return $this->hasMany(ServiceRequest::class, 'created_by');
    }

    public function acceptedRequests()
    {
        return $this->hasMany(ServiceRequest::class, 'accepted_by');
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }
}
