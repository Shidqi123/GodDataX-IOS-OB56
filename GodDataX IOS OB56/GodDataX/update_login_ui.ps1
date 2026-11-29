$b64 = (Get-Content "C:\Users\layan\Downloads\GodDataX IOS OB56\GodDataX\logo_base64.txt" -Raw).Trim()
$dataUri = "data:image/png;base64," + $b64

# 1. Update preview.html
$previewPath = "C:\Users\layan\Downloads\GodDataX IOS OB56\GodDataX\preview.html"
$content = Get-Content $previewPath -Raw -Encoding UTF8

$newLoginPreview = @"
      <!-- SCREEN 1: LOGIN VIEW (MATCHING USER INSPIRATION GRADIENT & PILL BUTTON) -->
      <div id="screen-login" class="absolute inset-0 flex flex-col justify-between px-6 pt-3 pb-8 transition-all duration-300" style="background: linear-gradient(180deg, #B80006 0%, #5A0003 32%, #140203 60%, #08080C 85%, #050508 100%);">
        
        <!-- Top Spacer & Brand Hero -->
        <div class="flex flex-col items-center text-center pt-8">
          <!-- Circular Dark Logo Crest with Embedded Base64 -->
          <div class="relative mb-3 flex items-center justify-center rounded-full bg-black/40 shadow-2xl p-1" style="width: 104px; height: 104px; box-shadow: 0 10px 25px rgba(0,0,0,0.6);">
            <img id="login-logo-img" src="$dataUri" alt="GodDataX Logo" class="rounded-full object-contain" style="width: 90px; height: 90px;">
          </div>
          
          <h2 class="text-[30px] font-bold tracking-[0.06em] text-white leading-tight">
            GodDataX iOS
          </h2>
          <span class="text-[10px] tracking-[0.2em] text-white/60 font-semibold mt-1">
            PREMIUM INTERFACE
          </span>
        </div>

        <!-- Lower Form Section: Welcome Back + Capsule Input + Red Pill Button -->
        <div class="space-y-4">
          <div class="text-center space-y-1">
            <h3 class="text-[22px] font-bold text-white tracking-wide">Welcome Back</h3>
            <p class="text-xs text-white/70">Sign in to continue</p>
          </div>

          <!-- Dark Charcoal Input Capsule -->
          <div class="relative flex items-center bg-[#22242D] border border-white/10 rounded-full px-4" style="height: 52px;">
            <div class="text-white/60 text-sm mr-3">🔑</div>
            <input id="license-input" type="text" placeholder="Masukkan Lisensi" class="bg-transparent text-sm font-semibold tracking-wider text-white focus:outline-none w-full placeholder-slate-400 uppercase">
            <button onclick="clearLicense()" class="text-white/40 hover:text-white text-xs px-1">✕</button>
          </div>

          <!-- Error notice if any -->
          <div id="login-error-msg" class="hidden text-xs text-red-300 font-bold text-center py-1.5 px-3 bg-red-600/20 rounded-full border border-red-500/30"></div>

          <!-- Red Pill Button LOGIN -->
          <button onclick="performLogin()" class="w-full rounded-full bg-[#E50914] hover:bg-[#FF1A24] text-white font-bold text-sm tracking-[0.15em] shadow-lg shadow-red-900/40 active:scale-[0.98] transition flex items-center justify-center" style="height: 52px;">
            LOGIN
          </button>

          <div class="text-center">
            <span class="text-[11px] text-white/40 font-medium tracking-wider">GodDataX Private Access</span>
          </div>
        </div>

      </div>
"@

$pattern1 = '(?s)<!-- SCREEN 1: LOGIN VIEW.*?<!-- SCREEN 2: MAIN DASHBOARD VIEW -->'
$replacement1 = $newLoginPreview + "`r`n`r`n      <!-- SCREEN 2: MAIN DASHBOARD VIEW -->"
$content = [regex]::Replace($content, $pattern1, $replacement1)
[System.IO.File]::WriteAllText($previewPath, $content, [System.Text.Encoding]::UTF8)
Write-Output "preview.html updated"

# 2. Update flutter_studio.html
$studioPath = "C:\Users\layan\Downloads\GodDataX IOS OB56\GodDataX\flutter_studio.html"
$studioContent = Get-Content $studioPath -Raw -Encoding UTF8

$newLoginStudio = @"
          <!-- 1. LOGIN SCREEN (MATCHING USER INSPIRATION) -->
          <div id="app-login" class="absolute inset-0 flex flex-col justify-between px-5 pt-2 pb-6" style="background: linear-gradient(180deg, #B80006 0%, #5A0003 32%, #140203 60%, #08080C 85%, #050508 100%);">
            
            <!-- Hero Brand Section -->
            <div class="flex flex-col items-center text-center pt-6">
              <div class="relative mb-2.5 flex items-center justify-center rounded-full bg-black/40 shadow-2xl p-1" style="width: 96px; height: 96px; box-shadow: 0 8px 20px rgba(0,0,0,0.6);">
                <img src="$dataUri" alt="GodDataX Logo" class="rounded-full object-contain" style="width: 82px; height: 82px;">
              </div>
              <h2 class="text-2xl font-bold tracking-wider text-white">
                GodDataX iOS
              </h2>
              <span class="text-[10px] tracking-[0.2em] text-white/60 font-semibold">
                PREMIUM INTERFACE
              </span>
            </div>

            <!-- Lower Form Section -->
            <div class="space-y-3.5">
              <div class="text-center space-y-0.5">
                <h3 class="text-xl font-bold text-white tracking-wide">Welcome Back</h3>
                <p class="text-[11px] text-white/70">Sign in to continue</p>
              </div>

              <!-- Charcoal Capsule Input -->
              <div class="flex items-center bg-[#22242D] border border-white/10 rounded-full px-3.5" style="height: 48px;">
                <span class="text-white/60 text-xs mr-2.5">🔑</span>
                <input id="app-license-input" type="text" placeholder="Masukkan Lisensi" class="bg-transparent text-white font-semibold tracking-wider focus:outline-none w-full uppercase text-xs placeholder-slate-400">
              </div>

              <!-- Error notice -->
              <div id="app-login-error" class="hidden text-[10px] text-red-300 font-bold text-center py-1 bg-red-600/20 rounded-full border border-red-500/30"></div>

              <!-- Red Pill Button -->
              <button onclick="handleAppLogin()" class="w-full rounded-full bg-[#E50914] hover:bg-[#FF1A24] text-white font-bold text-xs tracking-[0.15em] shadow-lg shadow-red-900/40 active:scale-98 transition flex items-center justify-center" style="height: 48px;">
                LOGIN
              </button>

              <div class="text-center">
                <span class="text-[10px] text-white/40 font-medium">GodDataX Private Access</span>
              </div>
            </div>

          </div>
"@

$pattern2 = '(?s)<!-- 1\. LOGIN SCREEN.*?<!-- 2\. DASHBOARD SCREEN -->'
$replacement2 = $newLoginStudio + "`r`n`r`n          <!-- 2. DASHBOARD SCREEN -->"
$studioContent = [regex]::Replace($studioContent, $pattern2, $replacement2)
[System.IO.File]::WriteAllText($studioPath, $studioContent, [System.Text.Encoding]::UTF8)
Write-Output "flutter_studio.html updated"

# Also sync to artifact directory
$artDir = "C:\Users\layan\.gemini\antigravity\brain\cbe95676-fb8f-4ea7-bd39-f2ffc694214b"
Copy-Item $previewPath -Destination "$artDir\goddatax_preview.html" -Force
Copy-Item $studioPath -Destination "$artDir\flutter_studio.html" -Force
Write-Output "Artifacts synced successfully"
