// Takes the loading message away when the app has drawn its first screen.
addEventListener('flutter-first-frame', () => document.getElementById('loading')?.remove());
