<!--- Halaman Daftar Pelanggan dengan Layout Modern --->
<x-app-layout>

    <!-- Flash Messages (pesan sukses/error) -->
    @livewire('flash-messages')

    <x-breadcrumb :items="[
        ['title' => 'Beranda', 'url' => route('home')],
        ['title' => 'Pelanggan', 'url' => route('pelanggan.index')],
    ]" />

    <x-sidebar />

    <!-- Konten Utama -->
    <div class="pt-6">
        <x-card>
            <x-card-header title="Data Pelanggan" description="Daftar lengkap pelanggan terdaftar">

                <!-- Tombol Aksi Utama -->
                <div class="flex justify-end mb-4">
                    <x-btn-primary>
                        <span>Tambah Pelanggan</span>
                    </x-btn-primary>
                    <a href="{{ route('pelanggan.create') }}" class="ml-3 inline-flex items-center rounded-md border border-gray-300 bg-white px-3 py-1.5 text-sm font-medium text-gray-700 hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary-500 focus-visible:ring-offset-2">
                        <svg class="w-3.5 h-3.5 mr-1.5 -ms-1.5 rtl:rotate-180" aria-hidden="true" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M12 5v.01M12 12v.01M12 19v.01M18 12l-6-6m0 0l6-6m-6 6l6 6"/></svg>
                        Buat Baru
                    </a>
                </div>

                <!-- Tabel Daftar -->
                <div overflow-x-auto rounded-lg border border-gray-200 bg-white shadow-sm DivTableShadow2evenRows">
                    <table class="min-w-full divide-y divide-gray-200">
                        <thead>
                            <tr class="bg-gray-50">
                                <th scope="class" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">No</th>
                                <th scope="class" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Nama</th>
                                <th scope="class" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Email</th>
                                <th scope="class" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                                <th scope="class" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Aksi</th>
                            </tr>
                        </thead>
                        <tbody class="bg-white divide-y divide-gray-200">
                        @foreach ($pelanggan as $index => $item)
                            <tr class="hover:bg-gray-50">
                                <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">{{ $index + 1 }}</td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ $item->nama }}</td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ $item->email }}</td>
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <span class="px-2 inline-flex text-xs rounded-full bg-green-100 text-green-800">{{ $item->status }}</span>
                                </td>
                                <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                                    <x-btn-secondary class="text-primary-600 hover:text-primary-500">
                                        <a href="{{ route('pelanggan.show', $item->id) }}">Lihat</a>
                                        |
                                        <a href="{{ route('pelanggan.edit', $item->id) }}">Edit</a>
                                        |
                                        <form action="{{ route('pelanggan.destroy', $item->id) }}" method="POST" class="inline">
                                            @csrf @method('DELETE')
                                            <button type="submit" onclick="return confirm('Yakin menghapus?');" class="text-red-600 hover:text-red-500">
                                                <svg class="w-3.5 h-3.5" aria-hidden="true" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24"><path class="stroke-2 stroke-current" d="M19 7l-.867 12.867A2 2 0 0116.133 21H7.867a2 2 0 01-1.995-1.867L8 7M5 7a2 2 0 012-2h10a2 2 0 012 2v1m-3 5h12v3H8v-3z"/><path class="stroke-2 stroke-current" d="M7 7l5 5v11a2 2 0 002 2h3a2 2 0 002-2v-11l5-5v-1M9 14l-3 3m6.398-6.398l-1.414-1.414M15 9l-3 3"/></svg>
                                            </button>
                                        </form>
                                    </x-btn-secondary>
                                </td>
                            </tr>
                        @endforeach
                        </tbody>
                    </table>
                </div>

                <!-- Paginasi -->
                <div class="flex justify-end pt-4">
                    {{ $pelangkan->links() }}
                </div>
            </x-card>
        </div>
    </div>

</x-app-layout>