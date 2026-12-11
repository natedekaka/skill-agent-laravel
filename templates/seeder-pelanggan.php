use App\Models\Pelanggan;
use Illuminate\Database\Seeder;
use Faker\Factory as Faker;

class PelangganSeeder extends Seeder
{
    public function run(): void
    {
        $faker = Faker::id_ID;

        // Generate 10 sample data pelanggan
        Pelanggan::create([
            'nama' => 'PT Solo Murni',
            'email' => 'contact@solomurni.co.id',
            'alamat' => 'Jl. Sudirman No. 1, Kota Solo',
            'status' => 'aktif',
        ]);

        for ($i = 0; $i < 9; $i++) {
            Pelanggan::create([
                'nama' => $faker->company,
                'email' => $faker->safeEmail,
                'alamat' => $faker->address,
                'status' => $random = fake()->randomElement(['aktif', 'nonaktif']),
            ]);
        }
    }
}