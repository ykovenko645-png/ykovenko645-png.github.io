index.html
<!DOCTYPE html>
<html lang="ru" class="dark">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Talismanmyzik — Музыкальная платформа</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.1"></script>
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
  <script>
    tailwind.config = {
      darkMode: 'class',
      theme: {
        extend: {
          fontFamily: { sans: ['Inter', 'system-ui', 'sans-serif'] },
          colors: {
            bgbase: '#09090d',
            surface: '#111118',
            surface2: '#181824',
            neoncyan: '#22d3ee',
            neonpurple: '#a855f7'
          }
        }
      }
    };
  </script>
  <style>
    body {
      background-color: #09090d;
      color: #f4f4f8;
      font-family: 'Inter', system-ui, sans-serif;
    }

    input[type="range"].player-range {
      -webkit-appearance: none;
      appearance: none;
      height: 5px;
      border-radius: 999px;
      background: rgba(255, 255, 255, 0.14);
      outline: none;
      cursor: pointer;
    }

    input[type="range"].player-range::-webkit-slider-thumb {
      -webkit-appearance: none;
      appearance: none;
      width: 14px;
      height: 14px;
      border-radius: 50%;
      background: linear-gradient(135deg, #22d3ee, #a855f7);
      box-shadow: 0 0 10px rgba(34, 211, 238, 0.65);
      cursor: pointer;
    }

    @keyframes eqPulse {
      0%, 100% { transform: scaleY(0.25); }
      50% { transform: scaleY(1); }
    }

    .eq-bar {
      width: 3px;
      height: 16px;
      border-radius: 999px;
      background: linear-gradient(180deg, #22d3ee, #a855f7);
      transform-origin: bottom;
      transform: scaleY(0.25);
    }

    .eq-active .eq-bar {
      animation: eqPulse 0.8s ease-in-out infinite;
    }
    .eq-active .eq-bar:nth-child(2) { animation-delay: 0.15s; }
    .eq-active .eq-bar:nth-child(3) { animation-delay: 0.3s; }
    .eq-active .eq-bar:nth-child(4) { animation-delay: 0.45s; }
  </style>
</head>
<body class="min-h-screen flex flex-col selection:bg-cyan-500/30 selection:text-cyan-200">

  <!-- Шапка -->
  <header class="sticky top-0 z-40 border-b border-white/10 bg-[#09090d]/85 backdrop-blur-xl">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 h-16 flex items-center justify-between gap-3">
      <!-- Логотип -->
      <a href="#" onclick="resetFilters()" class="flex items-center gap-2.5 shrink-0 group">
        <div class="w-9 h-9 rounded-xl bg-gradient-to-br from-cyan-400/20 to-purple-500/20 border border-cyan-400/40 flex items-center justify-center shadow-[0_0_20px_rgba(34,211,238,0.2)] group-hover:shadow-[0_0_26px_rgba(168,85,247,0.35)] transition">
          <span class="text-transparent bg-clip-text bg-gradient-to-tr from-cyan-400 to-purple-400 font-extrabold text-lg">T</span>
        </div>
        <span class="font-bold tracking-tight text-lg text-white">Talisman<span class="text-cyan-400">myzik</span></span>
      </a>

      <!-- Поиск (десктоп) -->
      <div class="hidden md:flex flex-1 max-w-md mx-4 relative">
        <input
          id="searchInput"
          type="text"
          placeholder="Поиск по трекам, артистам или жанрам..."
          class="w-full rounded-xl bg-surface2 border border-white/10 focus:border-cyan-400/60 focus:ring-2 focus:ring-cyan-400/20 px-4 py-2 text-sm text-white placeholder-zinc-400 outline-none transition"
        />
      </div>

      <!-- Статус и кнопки -->
      <div class="flex items-center gap-2 sm:gap-3 shrink-0">
        <span id="storageBadge" class="hidden sm:inline-flex items-center gap-1.5 text-xs px-2.5 py-1 rounded-full bg-white/5 border border-white/10 text-zinc-300">
          <span class="w-2 h-2 rounded-full bg-cyan-400"></span>
          Локально
        </span>

        <button
          id="profileBtn"
          type="button"
          class="px-3 py-2 rounded-xl text-sm font-medium bg-surface2 hover:bg-white/10 border border-white/10 text-zinc-200 transition"
        >
          Кабинет
        </button>

        <button
          id="openUploadBtn"
          type="button"
          class="px-3.5 py-2 rounded-xl text-sm font-semibold bg-gradient-to-r from-cyan-400 to-purple-500 text-zinc-950 hover:opacity-95 shadow-[0_0_20px_rgba(34,211,238,0.25)] transition cursor-pointer"
        >
          Опубликовать
        </button>
      </div>
    </div>

    <!-- Поиск (мобильный) -->
    <div class="md:hidden px-4 pb-3">
      <input
        id="mobileSearchInput"
        type="text"
        placeholder="Поиск треков, артистов, жанров..."
        class="w-full rounded-xl bg-surface2 border border-white/10 focus:border-cyan-400/60 px-3.5 py-2 text-sm text-white placeholder-zinc-400 outline-none"
      />
    </div>
  </header>

  <!-- Основной контент -->
  <main class="flex-1 max-w-7xl w-full mx-auto px-4 sm:px-6 pt-6 pb-32 space-y-8">
    <!-- Герой-баннер -->
    <section class="relative overflow-hidden rounded-3xl border border-white/10 bg-surface p-6 sm:p-10">
      <div class="pointer-events-none absolute -top-24 -right-24 w-80 h-80 rounded-full bg-purple-600/20 blur-3xl"></div>
      <div class="pointer-events-none absolute -bottom-24 -left-24 w-80 h-80 rounded-full bg-cyan-500/20 blur-3xl"></div>

      <div class="relative z-10 grid lg:grid-cols-12 gap-6 items-center">
        <div class="lg:col-span-7 space-y-4">
          <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full text-xs font-medium bg-cyan-400/10 border border-cyan-400/30 text-cyan-300">
            <span>Стрим • Загрузка • Скачивание</span>
          </div>
          <h1 class="text-3xl sm:text-5xl font-extrabold tracking-tight leading-tight">
            Твой звук без лишнего шума на <span class="text-transparent bg-clip-text bg-gradient-to-r from-cyan-400 via-sky-300 to-purple-400">Talismanmyzik</span>
          </h1>
          <p class="text-zinc-400 text-sm sm:text-base max-w-xl">
            Публикуй треки и биты, слушай онлайн с живым эквалайзером и забирай понравившиеся релизы в один клик.
          </p>
          <div class="flex flex-wrap gap-3 pt-1">
            <button
              type="button"
              onclick="playFirstTrack()"
              class="px-5 py-2.5 rounded-xl text-sm font-semibold bg-white text-zinc-950 hover:bg-zinc-200 transition cursor-pointer"
            >
              Слушать сейчас
            </button>
            <button
              type="button"
              onclick="document.getElementById('openUploadBtn').click()"
              class="px-5 py-2.5 rounded-xl text-sm font-semibold bg-surface2 hover:bg-white/10 border border-white/15 text-white transition cursor-pointer"
            >
              Загрузить трек
            </button>
          </div>
        </div>

        <div class="lg:col-span-5">
          <div class="rounded-2xl overflow-hidden border border-white/10 bg-surface2 shadow-2xl">
            <img
              src="data:image/svg+xml;utf8,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='450' viewBox='0 0 800 450'%3E%3Cdefs%3E%3ClinearGradient id='g1' x1='0%25' y1='0%25' x2='100%25' y2='100%25'%3E%3Cstop offset='0%25' stop-color='%2309090d'/%3E%3Cstop offset='50%25' stop-color='%2316132b'/%3E%3Cstop offset='100%25' stop-color='%230c2233'/%3E%3C/linearGradient%3E%3C/defs%3E%3Crect width='800' height='450' fill='url(%23g1)'/%3E%3Ccircle cx='620' cy='140' r='130' fill='%23a855f7' fill-opacity='0.22'/%3E%3Ccircle cx='210' cy='330' r='150' fill='%2322d3ee' fill-opacity='0.2'/%3E%3Crect x='150' y='215' width='18' height='80' rx='9' fill='%2322d3ee'/%3E%3Crect x='184' y='175' width='18' height='160' rx='9' fill='%2338bdf8'/%3E%3Crect x='218' y='135' width='18' height='230' rx='9' fill='%23818cf8'/%3E%3Crect x='252' y='165' width='18' height='175' rx='9' fill='%23a855f7'/%3E%3Crect x='286' y='200' width='18' height='105' rx='9' fill='%2322d3ee'/%3E%3Ctext x='340' y='225' fill='%23ffffff' font-family='Inter,sans-serif' font-size='38' font-weight='800'%3ETALISMAN MYZIK%3C/text%3E%3Ctext x='342' y='262' fill='%23a1a1aa' font-family='Inter,sans-serif' font-size='20'%3ENeon Audio Studio %26 Stream%3C/text%3E%3C/svg%3E"
              alt="Talismanmyzik баннер"
              class="w-full h-52 sm:h-60 object-cover"
            />
          </div>
        </div>
      </div>
    </section>

    <!-- Фильтры жанров и счётчик -->
    <section class="space-y-4">
      <div class="flex flex-wrap items-center justify-between gap-3">
        <div id="genreFilters" class="flex flex-wrap items-center gap-2"></div>
        <div id="trackCount" class="text-xs sm:text-sm text-zinc-400"></div>
      </div>

      <!-- Сетка треков -->
      <div id="tracksGrid" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4"></div>
    </section>
  </main>

  <!-- Закреплённый нижний плеер -->
  <div class="fixed bottom-0 inset-x-0 z-40 border-t border-white/10 bg-[#0d0d14]/95 backdrop-blur-xl">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 py-3 flex flex-col sm:flex-row items-center gap-3 sm:gap-5">
      <!-- Инфо о треке +
