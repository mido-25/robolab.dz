# ROBO LAB PWA

منصة تعليمية عربية/إنجليزية لتعلم Python والروبوتيك للمبتدئين، مبنية باستخدام React وVite وTypeScript.

## التشغيل المحلي

```bash
npm install
npm run dev
```

## فحص الأنواع والبناء

```bash
npm run typecheck
npm run build
npm run preview
```

يقوم أمر البناء بنسخ ملفات Pyodide إلى `public/pyodide` قبل إنشاء النسخة الثابتة حتى يمكن تخزين بيئة Python مؤقتاً للعمل دون اتصال بعد تحميلها أول مرة.

## النشر على GitHub Pages

1. تأكد أن المستودع اسمه `robolab.dz`.
2. احتفظ بـ `base: '/robolab.dz/'` في `vite.config.ts`.
3. من Settings → Pages اختر GitHub Actions كمصدر للنشر.
4. ادفع التغييرات إلى فرع `robo-lab-pwa-v1` أو شغّل workflow يدوياً.
5. رابط النشر المتوقع: https://mido-25.github.io/robolab.dz/

يستخدم التطبيق HashRouter لتعمل المسارات دون إعداد خادم.
## المحتوى

الدروس محفوظة كملفات JSON مستقلة في `src/content/lessons`. أضف ملف JSON جديداً وفق النوع `Lesson` وسيُكتشف تلقائياً أثناء البناء.

## العمل دون اتصال

يخزّن Service Worker صفحات التطبيق وملفاته المحلية بعد أول زيارة. يتم تخزين ملفات Pyodide المحلية التي يطلبها وقت تشغيل Python عند أول تشغيل للمحرر. قد تحتاج أول زيارة إلى اتصال إنترنت لتحميل موارد التطبيق والخطوط الخارجية؛ الخطوط تستخدم بدائل نظامية عند انقطاع الاتصال.

## ملاحظات تقنية

- محاكي Canvas تعليمي ثنائي الأبعاد، وليس محاكاة فيزيائية دقيقة.
- Blockly يولّد أوامر حركة محددة وآمنة للمحاكي.
- Pyodide يشغّل Python داخل المتصفح عبر WebAssembly.
- التقدم والنقاط محفوظة محلياً في localStorage؛ لا توجد حسابات أو قاعدة بيانات سحابية.
- لا توجد مفاتيح API أو خادم خلفي مطلوب.


## بنية التطوير

- `src/features/simulator` لمحاكي Canvas وBlockly.
- `src/features/python-editor` لمحرر Python وPyodide.
- `src/features/lessons` لعرض الدروس والاختبارات.
- `src/content/lessons` و`src/content/projects` للمحتوى المنفصل بصيغة JSON.
