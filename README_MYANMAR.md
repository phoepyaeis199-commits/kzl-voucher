# MikroTik Voucher Android App — Starter

ဒီ Project သည် RouterOS v7 ကို Wi-Fi/LAN မှ API ဖြင့် ချိတ်ဆက်ပြီး Hotspot user voucher များဖန်တီးရန်နှင့် 58mm Bluetooth ESC/POS printer ဖြင့် ရိုးရိုးစာရွက်ထုတ်ရန် Flutter starter ဖြစ်သည်။

## လိုအပ်ချက်
- Flutter stable (Dart 3.4+)
- Android Studio သို့မဟုတ် GitHub Actions
- RouterOS v7 router နှင့် API service ဖွင့်ထားရန်
- Android ဖုန်းနှင့် Bluetooth 58mm ESC/POS printer

## RouterOS ပြင်ဆင်မှု
1. RouterOS တွင် သီးသန့် API user တစ်ခုဖန်တီးပါ။ `read,write` လိုအပ်သည်။ Full admin account ကို App ထဲမသုံးပါနှင့်။
2. `/ip service` တွင် `api` ကိုဖွင့်ပါ (default TCP 8728)။
3. Firewall မှ API port ကို LAN subnet မှသာ ခွင့်ပြုပါ။
4. ဖုန်းနှင့် Router ကို Wi-Fi/LAN တစ်ခုတည်းတွင် ချိတ်ပါ။
5. Production တွင် API-SSL (8729) သို့မဟုတ် VPN/WireGuard ကို ဦးစားပေးပါ။ Plain API 8728 သည် encryption မရှိပါ။

## Build

```bash
flutter create --platforms=android --project-name=mikrotik_voucher .
# AndroidManifest.xml ကို ဒီ Project ထဲက permission setup အတိုင်း ပြန်ထည့်ပါ။
flutter pub get
flutter analyze
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`

## GitHub Actions
Project ကို GitHub repository အသစ်ထဲတင်ပြီး Actions tab မှ `Build Android APK` workflow ကို Run လုပ်ပါ။ အောင်မြင်လျှင် Artifacts မှ APK ကိုဒေါင်းနိုင်သည်။

## အသုံးပြုပုံ
1. App ကိုဖွင့်ပြီး Router IP, API port (8728), API username/password ထည့်ပါ။
2. Connect Router နှိပ်ပါ။
3. Hotspot Profile ရွေးပါ။
4. ဆိုင်နာမည်၊ Prefix၊ Voucher အရေအတွက်ထည့်ပြီး Generate နှိပ်ပါ။
5. Android Bluetooth Settings မှ Printer ကို Pair လုပ်ပါ။
6. App ရှိ Paired Printer များရှာရန်နှိပ်ပြီး Printer ရွေးပါ။
7. Voucher တစ်ခုချင်းစီဘေးက Print ကိုနှိပ်ပါ။

## လက်ရှိ Starter ကန့်သတ်ချက်
- Voucher code collision ဖြစ်လျှင် retry မလုပ်သေးပါ။
- Voucher history ကို local database ထဲ persistent သိမ်းခြင်း မပါသေးပါ။
- Bulk print တစ်ချက်နှိပ် feature မပါသေးပါ (Voucher တစ်ခုချင်း Print လုပ်နိုင်သည်)။
- Android 12+ တွင် Nearby devices/Bluetooth permission ကို App ကတောင်းမည်။
- Printer model မတူလျှင် ESC/POS output ကွာနိုင်သည်။
- RouterOS API response နှင့် Router configuration ပေါ်မူတည်ပြီး စမ်းသပ်ညှိနှိုင်းရန်လိုသည်။

**မစမ်းသပ်ရသေးသော Starter Code ဖြစ်ပြီး production-ready ဟု မယူဆပါနှင့်။** Real router ပေါ်မစမ်းမီ test router သို့မဟုတ် test hotspot profile သုံးပါ။
