<?php

namespace Database\Seeders;

use App\Models\LawyerProfile;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Admin user
        $admin = User::firstOrCreate(
            ['email' => env('ADMIN_EMAIL', 'admin@dilalmohamin.com')],
            [
                'name' => 'المدير',
                'password' => Hash::make(env('ADMIN_PASSWORD', 'Admin@12345')),
                'role' => 'admin',
            ]
        );
        $admin->profile()->firstOrCreate(['user_id' => $admin->id]);

        // Sample lawyer
        $lawyer = User::firstOrCreate(
            ['email' => 'lawyer@example.com'],
            [
                'name' => 'محمد أحمد',
                'password' => Hash::make('Password@123'),
                'role' => 'lawyer',
            ]
        );
        LawyerProfile::firstOrCreate(['user_id' => $lawyer->id], [
            'city' => 'القاهرة',
            'bio' => 'محامٍ متخصص في القضايا التجارية',
            'years_experience' => 5,
            'phone' => '01012345678',
            'whatsapp' => '01012345678',
            'show_contact_after_accept' => true,
        ]);

        // Sample open request
        \App\Models\ServiceRequest::firstOrCreate(
            ['title' => 'حضور جلسة استئناف تجاري'],
            [
                'created_by' => $lawyer->id,
                'description' => 'أحتاج محامٍ لحضور جلسة استئناف تجاري في محكمة القاهرة الاقتصادية',
                'city' => 'القاهرة',
                'specialty' => 'تجاري',
                'scheduled_at' => now()->addDays(3),
                'fee' => 500,
                'status' => 'open',
            ]
        );
    }
}
