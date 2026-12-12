# APPDA72 Agents — كيف توجّه النظام

وكلاء جاهزين كـ Cursor Skills (تطبيق الموبايل + لوحة التحكم):

| Agent | الأمر | دوره |
|-------|--------|------|
| **product-manager** | `/product-manager` أو «وكيل المنتج» | جاهزية البيع، الأولويات، توزيع المهام |
| **brand-identity** | `/brand-identity` أو «وكيل الهوية» | تطبيق هوية العميل (استاندباي لحد الـ pack) |
| **flutter-dev-senior** | `/flutter-dev-senior` أو «وكيل فلاتر سينيور» | فلاتر متقدم: أداء، packaging، GetX، منصات |
| **code-craft** | `/code-craft` أو «وكيل الكود» | جودة الكود، GetX، إصلاح جذري |
| **firebase-data** | `/firebase-data` أو «وكيل البيانات» | Firestore / Auth / schema |
| **payment-gateway-dev** | `/payment-gateway-dev` أو «وكيل الدفع» | Moyasar / Tap / Apple Pay / verify |
| **ui-ux-expert** | `/ui-ux-expert` أو «وكيل التصميم» | تقييم التصميم من 0–10 + تحسين فخم |
| **qa-tester** | `/qa-tester` أو «وكيل الاختبار» | اختبار تدفقات، باجز، أدلة |
| **github-ship** | `/github-ship` أو «وكيل الرفع» | commit / push / PR |
| **task-dispatcher** | `/task-dispatcher` أو «وكيل التوزيع» | إعادة صياغة البرومبت + توزيع تذاكر على المختصين قبل التنفيذ |

التنسيق الكامل: `/appda72-agents`

---

## متى تستخدم مين؟

- **باج منطقي / مخزون / كراش / استيراد** → `qa-tester` أو `code-craft` / `flutter-dev-senior`
- **دفع / ميسر / آبل باي / webhook** → `payment-gateway-dev`
- **أداء / splash / أيقونات / native** → `flutter-dev-senior`
- **الشكل مش مريح / عايز فخامة** → `ui-ux-expert`
- **شاشة جديدة أو فيتشر كاملة** → Pipeline: بيانات → كود → تصميم → اختبار → (رفع لو طُلب)

---

## قوالب أوامر جاهزة (انسخ)

### وكيل واحد
```
استخدم flutter-dev-senior: راجع أداء شاشة [الاسم]
```
```
استخدم payment-gateway-dev: أصلح verifyMoyasar / راجع المفاتيح
```
```
استخدم code-craft: راجع وأصلح [المشكلة]
```
```
استخدم ui-ux-expert: قيّم شاشة [الاسم] وادّيني سكور ثم حسّن لحد 8+
```
```
استخدم qa-tester: اختبر مسار [checkout / import / drop] وطلع تقرير باجز
```

### Pipeline كامل
```
نفّذ pipeline APPDA72 على [الشاشة/الفيتشر]:
1) firebase-data إن لزم
2) flutter-dev-senior أو code-craft يبني/يصلح
3) payment-gateway-dev لو المسار فلوس
4) ui-ux-expert يقيّم ويحسّن
5) qa-tester يعمل smoke ويبلغ Blockers
الهدف: […]
قيود: لا تكسر GetX imperative / استخدم Design System الأدمن / لا تسرّب secrets
```

### اختبار ثم إصلاح
```
qa-tester يلاقي الأخطاء → المختص يصلح الـ Blockers فقط → ui-ux-expert لمسة أخيرة لو لمسنا UI
```

---

## قواعد ذهبية للتوجيه

1. **حدد السطح**: Mobile app ولا Admin web؟
2. **حدد الهدف**: إصلاح / بناء / تقييم فقط / تحسين شكل / دفع
3. **حدد معيار النجاح**: مثال «السكور ≥ 8» أو «الأوردر ما يصفرش باقي المقاسات»
4. **لا تخلط الطلبات**: متطلبش من وكيل التصميم يصلح Firestore أو الدفع
5. **بعد كل pipeline**: اطلب من qa-tester smoke قصير قبل ما تعتبر الشغل خلص

---

## معيار Done لـ APPDA72
- الكود سليم وآمن تجاريًا
- UI ≥ 7.5 على السطح المتأثر (أو موافقة صريحة)
- P0 للمسار ده عدّى مع qa-tester
- مسارات الدفع: **payment-gateway-dev** Secure + مصفوفة دفع/إلغاء/فشل
