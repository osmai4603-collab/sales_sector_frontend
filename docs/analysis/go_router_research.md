# بحث: مكتبة `go_router` (Flutter)

> تاريخ إعداد البحث: 2026-12-18  
> سياق المشروع: هذا المستودع يستخدم `go_router: ^18.2.0` (راجع `pubspec.yaml`).

## 1) ما هي `go_router`؟

`go_router` هي حزمة توجيه (Routing) تصريحية (Declarative) لتطبيقات Flutter، مبنية على واجهة `Router` (Navigation 2) في Flutter. توفر واجهة مبنية على الروابط/المسارات (URL-based) للتنقل بين الشاشات، مع دعم الروابط العميقة (Deep Linking) وأنماط توجيه أخرى.

**المصدر الرسمي:**
- صفحة الحزمة على pub.dev: https://pub.dev/packages/go_router
- مستودع Flutter packages (README): https://github.com/flutter/packages/tree/main/packages/go_router

## 2) ما فائدتها؟ (لماذا نستخدمها)

وفق الوثائق الرسمية، أبرز فوائد `go_router`:

- **تنقل تصريحي قائم على المسارات (URL paths):** تعريف مسارات مثل `/users/:id` والتنقل إليها بسهولة.
- **تحليل معاملات المسار والاستعلام (Path/Query parameters):** استخراج قيم مثل `:id` أو `?filter=...` من `GoRouterState`.
- **دعم المسارات الفرعية (Sub-routes):** عرض أكثر من شاشة لمسار واحد (تنقل هرمي/متداخل).
- **إعادة التوجيه (Redirection):** تحويل المستخدم لمسار آخر حسب حالة التطبيق (مثل إرسال غير المسجل إلى صفحة تسجيل الدخول).
- **دعم عدة Navigators عبر ShellRoute / StatefulShellRoute:** مناسب لواجهات تحتوي شريط تنقل سفلي/جانبي يبقى ظاهرًا مع تبديل الأقسام.
- **دعم Material وCupertino:** تعمل مع `MaterialApp.router` و`CupertinoApp.router`.
- **دعم الروابط العميقة (Deep linking) والويب:** تكامل جيد مع سيناريوهات URL على الويب والروابط العميقة على المنصات.
- **التوافق مع Navigator API:** يمكن الاستمرار باستخدام `Navigator` في بعض الحالات (مع قيود مذكورة في الوثائق).
- **معالجة الأخطاء وحالات الاستعادة (Error handling / State restoration):** توجد مواضيع رسمية مخصصة لها.

**متى تكون مفيدة بشكل خاص؟**
- عندما يحتاج التطبيق إلى **deep linking** أو مزامنة المسار مع شريط عنوان المتصفح (Web).
- عندما يصبح التنقل معقدًا (مسارات متداخلة، قواعد حماية/صلاحيات، أكثر من Navigator).
- عندما نريد نموذج توجيه موحد وواضح بدل إدارة يدوية متفرقة للمسارات.

**ملاحظة من وثائق Flutter الرسمية:** للتطبيقات ذات المتطلبات المعقدة للتنقل والروابط العميقة يُنصح باستخدام حزمة توجيه مثل `go_router` (أو استخدام Router مباشرة للمستخدم المتقدم).

المصدر:
- Flutter Navigation & routing overview: https://docs.flutter.dev/ui/navigation

## 3) متى وكيف وأين نستخدمها؟

### متى نستخدمها؟
استخدم `go_router` عندما:
- يوجد أكثر من شاشة/تدفق تنقل.
- تحتاج لمسارات مسماة/قابلة للمشاركة (خاصة على الويب).
- تحتاج Deep Links (فتح شاشة محددة من رابط).
- تحتاج Redirect مبني على حالة (مصادقة، صلاحيات، Onboarding).
- تحتاج Shell/Bottom Navigation مع الحفاظ على حالة كل تبويب.

قد لا تحتاجها إذا كان التطبيق صغيرًا جدًا والتنقل بسيطًا ويمكن الاكتفاء بـ `Navigator` المباشر (حسب إرشادات Flutter).

### أين نستخدمها في بنية التطبيق؟
- في طبقة **التكوين/التجميع (App composition / bootstrap)** عادةً:
  - إنشاء كائن `GoRouter` واحد (مرة واحدة).
  - تمريره إلى `MaterialApp.router(routerConfig: _router)`.
- تعريف المسارات يكون غالبًا في ملف مركزي مثل:
  - `lib/app/router.dart` أو `lib/core/routing/app_router.dart` (حسب هيكلة المشروع).

### كيف نستخدمها؟ (الخطوات الأساسية)

#### أ) الإضافة للاعتماديات
في `pubspec.yaml`:
```yaml
dependencies:
  go_router: ^<version>
```
(في هذا المشروع: `go_router: ^18.2.0`)

#### ب) إنشاء إعدادات GoRouter
مثال مبسط (من الوثائق الرسمية):

```dart
import 'package:go_router/go_router.dart';

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);
```

#### ج) ربطها بالتطبيق
```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
    );
  }
}
```

**قاعدة مهمة (رسمية):** لا تنشئ `GoRouter` داخل `build()`.
- يجب إنشاؤه مرة واحدة وإعادة استخدامه (Top-level final أو داخل `State` مع `dispose()` عند الحاجة).
- إنشاؤه داخل `build` قد يسبب فقدان حالة التنقل وتسريبات (listeners) عند إعادة البناء.

المصدر:
- Get started: https://pub.dev/documentation/go_router/latest/topics/Get%20started-topic.html
- Configuration: https://pub.dev/documentation/go_router/latest/topics/Configuration-topic.html

## 4) شرح مكونات `go_router` الأساسية

> الأسماء أدناه هي أهم المكونات التي ستتعامل معها عمليًا عند استخدام الحزمة.

### 4.1 `GoRouter` (قلب الإعداد)
هو كائن إعداد التوجيه (Route configuration) للتطبيق.
- يُمرر إلى `MaterialApp.router` عبر `routerConfig`.
- يحتوي على قائمة `routes` وغيرها من الإعدادات.

**أهم خصائص/قدرات شائعة (موثقة رسميًا):**
- `routes`: قائمة المسارات (جذور الشجرة).
- `initialLocation`: تحديد المسار الابتدائي عند فتح التطبيق (عندما لا يوجد deep link).
- `redirect` / منطق إعادة التوجيه (راجع موضوع Redirection في docs).
- `refreshListenable`: لإعادة تقييم التوجيه عند تغير حالة (مثل حالة تسجيل الدخول).
- `debugLogDiagnostics`: تفعيل سجلات تشخيصية.
- `routerNeglect`: تعطيل تتبع تاريخ المتصفح (Web history) للتطبيق بالكامل (بحسب حاجة المنتج).

المصدر:
- https://pub.dev/documentation/go_router/latest/go_router/GoRouter-class.html
- https://pub.dev/documentation/go_router/latest/topics/Configuration-topic.html
- https://pub.dev/documentation/go_router/latest/topics/Navigation-topic.html

### 4.2 `GoRoute` (تعريف مسار)
يمثل مسارًا واحدًا داخل شجرة المسارات.
- أهم الحقول:
  - `path`: نمط المسار (مثل `/`, `/users/:userId`, `details` للمسار الفرعي).
  - `builder` أو `pageBuilder`: لبناء واجهة الشاشة.
  - `routes`: مسارات فرعية (children).
  - `name` (عند استخدام Named Routes).
  - `redirect` (على مستوى المسار/المستوى الأعلى حسب التصميم).

**مثال:**
```dart
GoRoute(
  path: '/users/:userId',
  builder: (context, state) => UserScreen(id: state.pathParameters['userId']!),
)
```

### 4.3 `GoRouterState` (حالة/سياق المسار الحالي)
كائن يُمرر إلى `builder`/`redirect` ويعطي معلومات عن المطابقة الحالية:
- `pathParameters` (مثل `userId`)
- `uri` و`uri.queryParameters` (لقراءة query string)
- `extra` (بيانات إضافية تُمرر مع التنقل)
- معلومات الموقع/المسار الكامل وغيرها (راجع API reference)

**قراءة Query Parameter:**
```dart
GoRoute(
  path: '/users',
  builder: (context, state) => UsersScreen(
    filter: state.uri.queryParameters['filter'],
  ),
);
```

### 4.4 `RouteBase` (النوع الأساس للمسارات)
النوع الأساسي الذي ترث منه أنواع المسارات مثل `GoRoute` و`ShellRoute` و`StatefulShellRoute`.
تستخدمه عندما تبني شجرة مسارات مختلطة.

### 4.5 `ShellRoute` (قشرة/تخطيط مشترك مع Navigator داخلي)
يُستخدم عندما تريد عرض "قشرة" ثابتة (Shell) مثل Scaffold يحتوي `BottomNavigationBar` أو Drawer، مع منطقة داخلية تتغير حسب المسار.

- يأخذ `builder` يستقبل `(context, state, child)` ويعيد الـ Shell.
- المسارات الداخلية توضع في `routes` داخل الـ shell.
- `child` هو الـ Navigator/المحتوى المطابق للمسار الفرعي.

**فائدة عملية:** إبقاء شريط التنقل ظاهرًا أثناء التنقل بين أقسام التطبيق.

المصدر:
- https://pub.dev/documentation/go_router/latest/topics/Configuration-topic.html
- https://pub.dev/documentation/go_router/latest/go_router/ShellRoute-class.html

### 4.6 `StatefulShellRoute` (Shell مع الحفاظ على حالة كل فرع)
نسخة متقدمة من `ShellRoute` للحالات التي تحتاج **الحفاظ على حالة كل تبويب/فرع** أثناء التنقل بينهما.
- ينشئ `Navigator` منفصل لكل فرع (Branch).
- مناسب جدًا لـ Bottom Navigation مع stacks مستقلة لكل تبويب.
- يوفر `StatefulNavigationShell` لإدارة التبديل بين الفروع (`goBranch`, `currentIndex`, ...).

**مكونات مرتبطة:**
- `StatefulShellBranch` (فرع/تبويب)
- `StatefulNavigationShell` (واجهة التحكم في القشرة stateful)

المصدر:
- https://pub.dev/documentation/go_router/latest/go_router/StatefulShellRoute-class.html
- مثال رسمي: https://github.com/flutter/packages/blob/main/packages/go_router/example/lib/stateful_shell_route.dart

### 4.7 `RoutingConfig` و `GoRouter.routingConfig` (توجيه ديناميكي)
تسمح بتحديث قائمة المسارات بعد إنشاء الـ router (Dynamic routing).
- تنشئ الراوتر عبر `GoRouter.routingConfig(...)` مع `ValueNotifier<RoutingConfig>`.
- عند تغيير قيمة الـ notifier يتم إعادة تفسير المسارات الحالية تلقائيًا.

**متى يفيد؟**
- عندما تتغير بنية المسارات نفسها Runtime (ليس مجرد redirect).
- سيناريوهات متقدمة (Feature flags / remote config / تجارب).

المصدر:
- https://pub.dev/documentation/go_router/latest/topics/Configuration-topic.html

### 4.8 آليات التنقل (Navigation APIs) التي توفرها الحزمة
من الوثائق الرسمية (Topic: Navigation):

- `context.go('/path')`  
  انتقال تصريحي إلى وجهة معينة (يستبدل stack الوجهة الحالية بما يناسب المسار الهدف).
- `context.push('/path')`  
  دفع شاشة فوق الحالية (Imperative) — لكن الوثائق تنبه من مشاكل محتملة مع Browser history.
- `context.pop()` / `context.pop(value)`  
  الرجوع (مع إمكانية إرجاع قيمة).
- `context.pushReplacement()` / `context.replace()` (حسب API المتاحة في الإصدار المستخدم)  
  لاستبدال الوجهة الحالية (راجع API reference للإصدار).
- دعم `Navigator` التقليدي (`Navigator.of(context).push(...)`) ما زال ممكنًا في بعض الحالات، لكن الصفحات المدفوعة بهذا الأسلوب قد لا تكون deep-linkable وقد تُزال عند تغييرات مسارات go_router.

**ملاحظات مهمة:**
- يمكن بناء URI مع query parameters عبر `Uri` ثم `toString()`.
- يمكن تمرير بيانات إضافية عبر `extra` واسترجاعها من `GoRouterState`.
- على الويب: يمكن تعطيل تتبع history باستخدام `Router.neglect(...)` أو `routerNeglect: true`.

المصدر:
- https://pub.dev/documentation/go_router/latest/topics/Navigation-topic.html

### 4.9 إعادة التوجيه (Redirection) وحراسة المسارات (Guards)
الوثائق الرسمية تخصص موضوعًا كاملًا لـ Redirection.
الاستخدام النموذجي:
- فحص حالة المصادقة/الصلاحيات.
- إعادة المستخدم إلى `/login` أو `/home` حسب الحالة.

يمكن أيضًا ربط إعادة التقييم بتغير حالة عبر `refreshListenable` (شائع مع `ChangeNotifier`).

المصدر:
- https://pub.dev/documentation/go_router/latest/topics/Redirection-topic.html

### 4.10 معالجة الأخطاء (Error handling)
توفر الحزمة آليات لعرض شاشة خطأ عند عدم تطابق مسار/حدوث مشكلة توجيه (راجع موضوع Error handling وخصائص مثل error builder/onException حسب الإصدار).

المصدر:
- https://pub.dev/documentation/go_router/latest/topics/Error%20handling-topic.html

### 4.11 Type-safe routes وNamed routes (خيارات متقدمة)
- **Type-safe routes:** أسلوب يولّد مسارات/تنقلات آمنة نوعيًا (مفيد لتقليل أخطاء السلاسل النصية).
- **Named routes:** التنقل بالاسم بدل المسار النصي (ما زال مدعومًا، لكن يجب اختيار النمط الأنسب لفريقك).

المصادر:
- https://pub.dev/documentation/go_router/latest/topics/Type-safe%20routes-topic.html
- https://pub.dev/documentation/go_router/latest/topics/Named%20routes-topic.html

## 5) مثال عملي مختصر (مسار + معامل + مسار فرعي)

```dart
final GoRouter router = GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'details/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final tab = state.uri.queryParameters['tab'];
            return DetailsScreen(id: id, tab: tab);
          },
        ),
      ],
    ),
  ],
);

// تنقل:
// context.go('/details/42?tab=info');
```

هذا النمط يوضح:
- مسار فرعي (`details/:id`) تحت `/`
- Parameter (`id`)
- Query parameter (`tab`)

## 6) أفضل ممارسات سريعة (مستخلصة من الوثائق الرسمية)

- أنشئ `GoRouter` مرة واحدة ولا تعيد إنشاءه في `build`.
- استخدم `redirect`/`refreshListenable` للتعامل مع تغيّر الحالة بدل إعادة بناء الراوتر.
- استخدم `ShellRoute`/`StatefulShellRoute` لتخطيطات التنقل المشتركة (BottomNav/SideNav).
- استخدم `go` للتنقل التصريحي القياسي، وكن حذرًا مع `push` على الويب بسبب تاريخ المتصفح.
- فعّل `debugLogDiagnostics` أثناء التطوير لتشخيص سلوك التوجيه.

## 7) خلاصة

`go_router` هو خيار التوجيه الموصى به عمليًا لكثير من تطبيقات Flutter عندما تحتاج إلى تنقل مبني على URL، وDeep Linking، وإعادة توجيه حسب الحالة، ومسارات متداخلة أو shell navigation. هو يبسّط Navigation 2 عبر واجهة تصريحية عالية المستوى، مع مرونة كافية للتطبيقات المتوسطة والكبيرة.

## 8) مصادر رسمية موثوقة (تم الاعتماد عليها)

1. Flutter Docs — Navigation and routing (رسمي):  
   https://docs.flutter.dev/ui/navigation
2. go_router package on pub.dev (الصفحة الرسمية للحزمة):  
   https://pub.dev/packages/go_router
3. go_router API docs (pub.dev documentation):  
   https://pub.dev/documentation/go_router/latest/
4. Get started topic (رسمي من توثيق الحزمة):  
   https://pub.dev/documentation/go_router/latest/topics/Get%20started-topic.html
5. Configuration topic (رسمي من توثيق الحزمة):  
   https://pub.dev/documentation/go_router/latest/topics/Configuration-topic.html
6. Navigation topic (رسمي من توثيق الحزمة):  
   https://pub.dev/documentation/go_router/latest/topics/Navigation-topic.html
7. go_router README (المستودع الرسمي flutter/packages):  
   https://github.com/flutter/packages/tree/main/packages/go_router
8. StatefulShellRoute example (المستودع الرسمي):  
   https://github.com/flutter/packages/blob/main/packages/go_router/example/lib/stateful_shell_route.dart
9. go_router changelog (رسمي):  
   https://github.com/flutter/packages/blob/main/packages/go_router/CHANGELOG.md

> ملاحظة: تم الرجوع إلى الوثائق الرسمية (Flutter docs + pub.dev + flutter/packages GitHub) لضمان الموثوقية. تفاصيل API قد تختلف قليلًا بين الإصدارات؛ لذلك يُفضّل دائمًا مطابقة السلوك مع إصدار المشروع (`^18.2.0`).
