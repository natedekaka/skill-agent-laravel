<!-- Flash Messages Component (Livewire) -->
<div class="fixed top-4 right-4 z-50 space-y-2">
    @foreach (session()->get('success') as $message)
        <div class="alert alert-success fade show" role="alert">
            <span>{{ $message }}</span>
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
        </div>
    @endforeach

    @foreach (session()->get('error') as $message)
        <div class="alert alert-danger fade show" role="alert">
            <span>{{ $message }}</span>
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
        </div>
    @endforeach

    @foreach (session()->get('warning') as $message)
        <div class="alert alert-warning fade show" role="alert">
            <span>{{ $message }}</span>
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
        </div>
    @endforeach

    @foreach (session()->get('info') as $message)
        <div class="alert alert-info fade show" role="alert">
            <span>{{ $message }}</span>
            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                <span aria-hidden="true">&times;</span>
            </button>
        </div>
    @endforeach
</div>