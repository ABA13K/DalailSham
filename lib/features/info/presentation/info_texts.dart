/// One heading and the paragraph under it on an information page.
class InfoSection {
  const InfoSection(this.title, this.body);

  final String title;
  final String body;
}

/// The words of the app's information pages, in both languages the app speaks.
abstract final class AppInfoTexts {
  static const lastUpdated = '28/11/2026';
  static const privacyLastUpdated = '19/12/2026';

  static const address =
      'سوريا، دمشق، مشروع دمر، سوق الشام المركزي';
  static const addressEn =
      'Syria, Damascus, Project Dummar, Al-Sham Central Market';
  static const phone = '+963 998 996 560';
  static const email = 'info@dalildimashq.com';
  static const mapUrl = 'https://maps.app.goo.gl/h4GSDyw4HQQDrUux8';

  static const aboutAr = <InfoSection>[
    InfoSection(
      'دليل دمشق',
      'دليل على الموقع والتطبيق يساعدك على الوصول إلى مطاعم دمشق ومقاهيها '
          'ومتاجرها وخدماتها. يرتّب الأماكن حسب الفئات والمناطق، ويتيح البحث '
          'والتقييمات والصور والقوائم وساعات العمل ووسائل التواصل، وإذا اخترت '
          'مشاركة موقعك يعرض الأقرب إليك أولاً.',
    ),
    InfoSection(
      'لأصحاب الأماكن',
      'يقدّم صاحب المطعم أو المتجر أو الخدمة طلب انضمام، وبعد المراجعة تظهر '
          'صفحة مكانه في الدليل بما ينشره من وصف وصور ومنتجات.',
    ),
  ];

  static const aboutEn = <InfoSection>[
    InfoSection(
      'Dalil Dimashq',
      'A guide on the web and in the app that helps you reach the restaurants, '
          'cafés, shops and services of Damascus. It sorts places by category '
          'and region and offers search, reviews, photos, menus, opening hours '
          'and contact details; if you choose to share your location it puts the '
          'nearest places first.',
    ),
    InfoSection(
      'For place owners',
      'A restaurant, shop or service owner sends a join request, and once it is '
          'reviewed their place appears in the guide with the description, '
          'photos and products they publish.',
    ),
  ];

  static const privacyIntroAr = "توضّح هذه السياسة كيف يتعامل دليل دمشق مع معلوماتك عند استخدام الموقع أو التطبيق للبحث عن المطاعم والمقاهي والمتاجر والخدمات في دمشق. استمرارك في استخدام الخدمة يعني أنك اطلعت على هذه السياسة. تُقرأ هذه السياسة مع شروط الخدمة.";
  static const privacyIntroEn = "This policy explains how Dalil Dimashq handles your information when you use the website or app to search for restaurants, cafés, shops and services in Damascus. Continuing to use the service means you have reviewed this policy. It should be read together with the terms of service.";

  static const privacyAr = <InfoSection>[
    InfoSection(
      "1. عن التطبيق",
      "دليل دمشق منصة تعرض أماكن مدينة دمشق وخدماتها بالعربية والإنجليزية، عبر الموقع والتطبيق.\nتشمل الخدمة تصفح الفئات والمناطق، البحث، صفحات الأماكن، القوائم، التقييمات، القصص، المفضلة، والإشعارات، مع خيار ترتيب الأماكن القريبة منك.\nالغرض من الخدمة مساعدتك على اكتشاف الأماكن والتواصل معها عبر الوسائل التي ينشرها أصحابها، وليست بديلاً عن زيارة المكان أو الاتفاق المباشر معه.",
    ),
    InfoSection(
      "2. الفئات المستهدفة",
      "تستهدف الخدمة الزائرين والمستخدمين الراغبين في اكتشاف مطاعم دمشق ومقاهيها ومتاجرها وخدماتها، بالعربية أو الإنجليزية، على الموقع أو في التطبيق.\nتستهدف أيضاً أصحاب الأماكن والشركاء الذين يقدّمون طلب انضمام لنشر صفحة مكانهم بعد المراجعة.\nالخدمة موجهة لمن أتمّ 16 عاماً فأكثر. من هم دون هذا السن لا يُسمح لهم بإنشاء حساب إلا بموافقة ولي الأمر، وتُطبَّق عليهم سياسة القاصرين أدناه.",
    ),
    InfoSection(
      "3. سياسة القاصرين",
      "الدليل موجه للتعرّف على أماكن دمشق، وليس لإنشاء حسابات للأطفال دون 16 عاماً.\nإذا تبيّن أن حساباً يخص طفلاً دون هذا السن من غير موافقة ولي الأمر، يمكننا إغلاقه وحذف بياناته.\nإذا كنت ولي أمر وترى أن قاصراً قدّم بياناته دون موافقتك، راسلنا عبر قنوات التواصل المذكورة في هذه السياسة لنتخذ الإجراء المناسب.",
    ),
    InfoSection(
      "4. المعلومات التي نجمعها",
      "عند إنشاء حساب قد نطلب الاسم، البريد الإلكتروني، رقم الموبايل، كلمة المرور، صورة الحساب، الجنس، العنوان، ومعلومات العمل، إضافة إلى لغة الواجهة. تُحفظ كلمة المرور بشكل مشفّر ولا نعرضها كنص واضح.\nإذا اخترت «استخدم موقعي» نستخدم إحداثيات جهازك لترتيب الأماكن حسب القرب. الموقع اختياري، ويمكنك إخفاء المسافة في أي وقت. رفض الإذن لا يمنعك من البحث بالاسم أو المنطقة.\nإذا فعّلت الإشعارات قد نحفظ رمز جهازك لإيصالها. ونحفظ أيضاً ما ترسله بنفسك: التقييمات، المفضلة، وطلبات انضمام الشركاء.\nبيانات الأماكن التي يديرها الشركاء، مثل الاسم والوصف والصور وساعات العمل والأسعار ووسائل التواصل، تُعرض في الصفحات العامة بحسب ما ينشرونه.\nلتشغيل الخدمة نسجل معلومات لازمة مثل لغة العرض، جلسة التصفح، وعمليات البحث.",
    ),
    InfoSection(
      "5. كيف نستخدم المعلومات",
      "نستخدم البيانات لتشغيل الحساب وتسجيل الدخول، وعرض الدليل ونتائج البحث والأماكن القريبة، وإرسال الإشعارات التي تطلبها، ومراجعة طلبات الشركاء والمحتوى قبل نشره عند الحاجة.\nنستخدمها أيضاً لحماية الخدمة من إساءة الاستخدام وتحسين تجربة التصفح. لا نبيع بياناتك الشخصية.",
    ),
    InfoSection(
      "6. التوصيات في التطبيق",
      "قد يعرض الدليل توصيات واقتراحات مثل الأماكن الأعلى تقييماً، وأماكن مختارة، وأماكن قريبة منك، ونتائج بحث مرتبة حسب الصلة.\nتعتمد هذه التوصيات على بيانات الدليل المنشورة، والتقييمات، والفئة والمنطقة، وعلى موقعك فقط إذا اخترت مشاركته.\nالتوصية أداة مساعدة للاكتشاف وليست ضماناً لجودة المكان أو دقّة كل معلومة. أماكن الإعلان تُعرض كإعلان وليست توصية كاملة ما لم يُوضَّح ذلك.",
    ),
    InfoSection(
      "7. متى تظهر المعلومات أو تُشارك",
      "التقييم الذي تنشره يظهر للزوار. وصف المكان وصوره ووسائل التواصل التي يختار الشريك نشرها تظهر في صفحته العامة.\nقد نعالج البيانات عبر مزودي الاستضافة والتقنية بالقدر اللازم لتشغيل الخدمة، أو نشاركها إذا طلبت ذلك جهة مختصة بموجب القانون.\nلا نرسل رقم موبايلك أو بريدك إلى أصحاب الأماكن. التواصل معهم يتم إذا اخترت أنت وسائلهم المنشورة، مثل الاتصال أو واتساب.",
    ),
    InfoSection(
      "8. حقوق المستخدم",
      "يحق لك طلب الاطلاع على بيانات حسابك وتصحيحها أو تحديثها، وطلب حذف الحساب والبيانات المرتبطة به حيث يسمح القانون وبما تسمح به أدوات الخدمة.\nيحق لك رفض مشاركة الموقع، وإخفاء المسافة، ورفض الإشعارات أو إيقافها، واستخدام الدليل للبحث بالاسم أو المنطقة دون مشاركة موقعك.\nيحق لك تقديم شكوى أو تظلّم بشأن الخصوصية أو استخدام بياناتك، والحصول على رد خلال مدة معقولة بعد التحقق من هويتك عند الحاجة.",
    ),
    InfoSection(
      "9. مسؤوليات المستخدم",
      "أنت مسؤول عن صحة البيانات التي تقدّمها، وعن الحفاظ على كلمة المرور وعدم مشاركتها، وعن استخدام الخدمة بطريقة مشروعة.\nأنت مسؤول عن محتوى ما تنشره من تقييمات أو طلبات، وعن عدم نشر معلومات خاصة بالآخرين، وعن احترام شروط الخدمة وسياسة الاستخدام.\nإذا شاركت موقعك أو فعّلت الإشعارات فذلك باختيارك، ويمكنك التراجع عن ذلك من إعدادات جهازك أو من داخل الخدمة حيث تتوفر.",
    ),
    InfoSection(
      "10. آلية حماية حقوق المستخدم والشكاوى",
      "لحماية حقوقك راسلنا على info@dalildimashq.com أو عبر صفحة اتصل بنا، مع توضيح الطلب: اطلاع، تصحيح، حذف، اعتراض على استخدام بيانات، أو شكوى.\nنراجع الطلب ونرد عبر قناة التواصل التي استلمنا منها، وقد نطلب ما يثبت هويتك قبل تنفيذ طلب يخص حساباً.\nإذا لم تكن راضياً عن الرد، يمكنك إعادة المراسلة مع تفاصيل إضافية. وتبقى لك الحقوق التي يقررها القانون المعمول به.",
    ),
    InfoSection(
      "11. الإجراءات",
      "نتخذ إجراءات تشغيلية لحماية الخدمة: مراجعة طلبات الشركاء قبل النشر عند الحاجة، ومراجعة المحتوى المخالف، وتقييد الوصول إلى بيانات الحساب، وتشفير كلمة المرور.\nعند طلب حذف الحساب نحذف أو نفصل البيانات الشخصية بحسب الإمكان، وقد نحتفظ بالحد الأدنى اللازم لالتزام قانوني أو لنزاع قائم.\nعند ورود شكوى أو بلاغ عن محتوى أو حساب، نراجع البلاغ، وقد نخفي المحتوى أو نطلب تصحيحه أو نعلّق الحساب إلى حين انتهاء المراجعة.",
    ),
    InfoSection(
      "12. الجلسة واللغة",
      "نستخدم جلسة المتصفح لتذكّر اللغة التي اخترتها، وموقعك إذا شاركته، ولإبقاء تسجيل الدخول.\nهذه الجلسة جزء من تشغيل الموقع، وليست أداة لتتبعك إعلانياً عبر مواقع أخرى.",
    ),
    InfoSection(
      "13. الاحتفاظ بالبيانات وحذفها",
      "نحتفظ ببيانات الحساب ما دام الحساب موجوداً. يمكنك طلب حذف الحساب من داخل التطبيق حيث تتوفر هذه الإمكانية، أو بمراسلتنا عبر قنوات دليل دمشق.\nقد نحتفظ بالحد الأدنى اللازم لالتزام قانوني أو لنزاع قائم. التقييم المنشور قد يبقى بعد حذف الحساب من غير ربطه باسمك، أو يُحذف بحسب ما تسمح به أدوات الخدمة.",
    ),
    InfoSection(
      "14. الأمان",
      "نتخذ إجراءات معقولة لحماية البيانات، منها تشفير كلمة المرور وتقييد الوصول إليها.\nلا توجد وسيلة نقل أو تخزين آمنة بالكامل. استخدم كلمة مرور قوية ولا تشاركها مع أحد.",
    ),
    InfoSection(
      "15. الجهة المسؤولة وواجباتها",
      "الجهة المسؤولة عن تشغيل الموقع والتطبيق هي دليل دمشق، ومقرّها: سوريا، دمشق، مشروع دمر، سوق الشام المركزي.\nللتواصل: الهاتف +9639989966560، والبريد الإلكتروني info@dalildimashq.com، وصفحة اتصل بنا على الموقع.\nتلتزم الجهة بجمع البيانات بالقدر اللازم لتشغيل الخدمة، وحمايتها بإجراءات معقولة، وعدم بيع البيانات الشخصية، والرد على طلبات المستخدمين المتعلقة بخصوصيتهم، ومراجعة المحتوى وطلبات الشركاء وفق هذه السياسة وشروط الخدمة.",
    ),
    InfoSection(
      "16. حقوق الجهة وخصوصية معلوماتها",
      "لدليل دمشق حق تشغيل الخدمة وإدارتها ومراجعة المحتوى وطلبات الانضمام، وحق حماية أنظمتها وبياناتها التشغيلية من إساءة الاستخدام.\nمعلومات الجهة غير المنشورة، مثل بيانات الدخول الإدارية وسجلات التشغيل الداخلية وبيانات التواصل غير المعلنة، محمية ولا يجوز الاطلاع عليها أو نسخها أو استخدامها من غير إذن.\nاسم دليل دمشق وشعاره وتصميم الموقع والتطبيق ومحتوى الدليل المنظم خاص بالخدمة، ولا يجوز نسخه كاملاً أو إعادة نشره تجارياً من غير إذن.",
    ),
    InfoSection(
      "17. مخالفة سياسة الاستخدام والإجراءات",
      "يُعد مخالفةً نشر محتوى مسيء أو مضلل أو مخالف للقانون، وانتحال صفة مكان أو شخص، ومحاولة اختراق الخدمة، وجمع بيانات المستخدمين من غير إذن، وإساءة استخدام التقييمات أو طلبات الانضمام.\nعند المخالفة يجوز لدليل دمشق تنبيه المستخدم، وإخفاء المحتوى أو حذفه، وتعليق الحساب أو إغلاقه، ورفض طلب الشريك أو إيقاف صفحة المكان، وإبلاغ الجهات المختصة إذا اقتضى القانون ذلك.\nتفاصيل الاستخدام المقبول والإجراءات المرتبطة به موضحة أيضاً في شروط الخدمة، وتُطبَّق مع هذه السياسة.",
    ),
    InfoSection(
      "18. تحديث هذه السياسة",
      "قد نحدّث هذه السياسة عند تغيّر الخدمة. يظهر تاريخ آخر تحديث في أعلى الصفحة، واستمرارك في الاستخدام بعد النشر يعني اطلاعك على النسخة الجديدة.",
    ),
    InfoSection(
      "19. التواصل",
      "لطلب الوصول إلى بياناتك أو تصحيحها أو حذفها، أو لتقديم شكوى، أو لأي سؤال عن الخصوصية، راسلنا على info@dalildimashq.com أو عبر صفحة اتصل بنا.",
    ),
  ];

  static const privacyEn = <InfoSection>[
    InfoSection(
      "1. About the application",
      "Dalil Dimashq is a platform presenting places and services in Damascus in Arabic and English through its website and app.\nThe service includes browsing categories and areas, search, place pages, menus, reviews, stories, favourites and notifications, with the option to order places by proximity.\nThe service helps you discover places and contact them through the channels their owners publish; it is not a substitute for visiting a place or making arrangements directly with it.",
    ),
    InfoSection(
      "2. Intended audience",
      "The service is intended for visitors and users who want to discover Damascus restaurants, cafés, shops and services in Arabic or English, on the website or app.\nIt is also intended for place owners and partners who submit a request to publish a place page after review.\nThe service is intended for people aged 16 and over. Those under that age may create an account only with a guardian’s consent and are subject to the minors policy below.",
    ),
    InfoSection(
      "3. Minors policy",
      "The guide is intended for discovering places in Damascus, not for creating accounts for children under 16.\nIf an account is found to belong to a child under that age without a guardian’s consent, we may close it and delete its data.\nIf you are a guardian and believe that a minor has provided information without your consent, contact us using the channels in this policy so we can take appropriate action.",
    ),
    InfoSection(
      "4. Information we collect",
      "When creating an account, we may request your name, email, mobile number, password, profile picture, gender, address and business information, as well as your interface language. The password is stored in encrypted form and is not displayed as plain text.\nIf you choose “Use my location”, we use your device coordinates to order places by proximity. Location is optional, and you can hide the distance at any time. Refusing permission does not prevent you from searching by name or area.\nIf you enable notifications, we may store your device token to deliver them. We also store what you submit yourself: reviews, favourites and partner join requests.\nData about places managed by partners, such as names, descriptions, photos, opening hours, prices and contact details, is displayed on public pages as published by the partners.\nTo operate the service, we record necessary information such as display language, browsing session and searches.",
    ),
    InfoSection(
      "5. How we use information",
      "We use data to operate accounts and sign in, show the guide, search results and nearby places, send notifications you request, and review partner requests and content before publication when needed.\nWe also use it to protect the service from abuse and improve browsing. We do not sell your personal data.",
    ),
    InfoSection(
      "6. Recommendations in the application",
      "The guide may display recommendations and suggestions such as top-rated places, selected places, places near you and search results ordered by relevance.\nThese recommendations depend on published guide data, reviews, category and area, and on your location only if you choose to share it.\nA recommendation helps discovery and is not a guarantee of a place’s quality or the accuracy of every detail. Advertising placements are shown as ads and are not a full endorsement unless stated otherwise.",
    ),
    InfoSection(
      "7. When information appears or is shared",
      "Reviews you publish are visible to visitors. The place description, photos and contact details a partner chooses to publish appear on its public page.\nWe may process data through hosting and technology providers as necessary to operate the service, or share it if requested by a competent authority under the law.\nWe do not send your mobile number or email to place owners. You contact them if you choose their published channels, such as a phone call or WhatsApp.",
    ),
    InfoSection(
      "8. User rights",
      "You may request access to, correction or updating of your account data, and request deletion of your account and associated data where permitted by law and supported by the service tools.\nYou may refuse to share location, hide distance, refuse or turn off notifications, and search the guide by name or area without sharing your location.\nYou may raise a complaint or grievance about privacy or use of your data and receive a response within a reasonable time, after identity verification where needed.",
    ),
    InfoSection(
      "9. User responsibilities",
      "You are responsible for the accuracy of information you provide, for protecting your password and not sharing it, and for using the service lawfully.\nYou are responsible for the content of reviews or requests you submit, for not publishing other people’s private information, and for respecting the terms of service and acceptable use policy.\nSharing location and enabling notifications are your choice; you can reverse these choices in your device settings or within the service where available.",
    ),
    InfoSection(
      "10. Protecting user rights and complaints",
      "To protect your rights, contact us at info@dalildimashq.com or through the Contact Us page, specifying whether your request concerns access, correction, deletion, objection to data use or a complaint.\nWe review the request and respond through the channel on which it was received, and may ask for proof of identity before carrying out an account-related request.\nIf you are dissatisfied with the response, you may contact us again with additional details. Your rights under applicable law remain unaffected.",
    ),
    InfoSection(
      "11. Procedures",
      "We take operational measures to protect the service: reviewing partner requests before publication where needed, reviewing violating content, restricting access to account data, and encrypting passwords.\nWhen an account deletion is requested, we delete or disassociate personal data where possible and may retain the minimum needed for a legal obligation or an ongoing dispute.\nWhen we receive a complaint or report about content or an account, we review it and may hide the content, request correction or suspend the account until the review is complete.",
    ),
    InfoSection(
      "12. Session and language",
      "We use the browser session to remember your chosen language and your location if shared, and to keep you signed in.\nThis session is part of operating the website and is not a tool for advertising tracking across other websites.",
    ),
    InfoSection(
      "13. Data retention and deletion",
      "We retain account data while the account exists. You can request account deletion from within the app where available, or by contacting us through Dalil Dimashq’s channels.\nWe may retain the minimum needed for a legal obligation or ongoing dispute. A published review may remain after account deletion without being linked to your name, or be deleted as the service tools allow.",
    ),
    InfoSection(
      "14. Security",
      "We take reasonable measures to protect data, including password encryption and restricted access.\nNo method of transmission or storage is completely secure. Use a strong password and do not share it with anyone.",
    ),
    InfoSection(
      "15. Responsible entity and its duties",
      "Dalil Dimashq is responsible for operating the website and app, and is located at: Syria, Damascus, Project Dummar, Al-Sham Central Market.\nContact: telephone +9639989966560, email info@dalildimashq.com, or the Contact Us page on the website.\nThe entity undertakes to collect only the data needed to operate the service, protect it with reasonable measures, not sell personal data, respond to users’ privacy requests, and review content and partner applications in accordance with this policy and the terms of service.",
    ),
    InfoSection(
      "16. Rights of the entity and privacy of its information",
      "Dalil Dimashq has the right to operate and manage the service, review content and join requests, and protect its systems and operational data from abuse.\nUnpublished information, such as administrative credentials, internal operating records and undisclosed contact details, is protected and may not be accessed, copied or used without permission.\nThe Dalil Dimashq name, logo, website and app design, and organized guide content belong to the service and may not be copied in full or republished commercially without permission.",
    ),
    InfoSection(
      "17. Violations of the use policy and measures",
      "Violations include publishing offensive, misleading or unlawful content, impersonating a place or person, attempting to compromise the service, collecting user data without permission, and misusing reviews or join requests.\nIn response, Dalil Dimashq may warn the user, hide or delete content, suspend or close the account, reject a partner request or disable a place page, and notify competent authorities where required by law.\nAcceptable use and related measures are also detailed in the terms of service and apply alongside this policy.",
    ),
    InfoSection(
      "18. Updates to this policy",
      "We may update this policy when the service changes. The last-updated date appears at the top of the page, and continued use after publication means you have reviewed the new version.",
    ),
    InfoSection(
      "19. Contact",
      "To request access to, correction or deletion of your data, submit a complaint, or ask a privacy question, contact us at info@dalildimashq.com or through the Contact Us page.",
    ),
  ];

  static const termsAr = <InfoSection>[
    InfoSection(
      'الخدمة',
      'دليل دمشق يساعد على إيجاد المطاعم والمقاهي والمتاجر والخدمات في دمشق عبر '
          'البحث والفئات والمناطق والتقييمات والقوائم والقصص. معلومات الأماكن '
          'يقدّمها أصحابها أو تُعرض في الدليل، وقد تتغير ساعات العمل أو الأسعار '
          'أو التوفر دون إشعار مسبق. الاستمرار في الاستخدام يعني الموافقة على '
          'الشروط، وسياسة الخصوصية تُقرأ معها.',
    ),
    InfoSection(
      'الحساب',
      'أنت مسؤول عن صحة بيانات حسابك والحفاظ على كلمة المرور، ولا تنشئ حساباً '
          'باسم شخص آخر. يمكن تعليق الحساب أو إغلاقه عند مخالفة الشروط أو '
          'الإضرار بالخدمة أو المستخدمين.',
    ),
    InfoSection(
      'الاستخدام المقبول',
      'استخدم الدليل لأغراض مشروعة. يُمنع نشر محتوى مسيء أو مضلل أو مخالف '
          'للقانون، أو محاولة اختراق الخدمة، أو جمع بيانات المستخدمين دون إذن، '
          'أو انتحال صفة مكان أو شخص.',
    ),
    InfoSection(
      'التقييمات والمحتوى',
      'أنت صاحب تقييمك، وتمنح دليل دمشق حقاً غير حصري لعرضه داخل الخدمة. اكتب '
          'عن تجربة حقيقية دون إهانات أو معلومات خاصة بالآخرين. يمكن إخفاء أو '
          'حذف أي محتوى مخالف.',
    ),
    InfoSection(
      'الشركاء وأصحاب الأماكن',
      'إرسال طلب الانضمام لا يعني قبوله تلقائياً؛ تتم مراجعته قبل تحويل الحساب '
          'إلى شريك. الشريك مسؤول عن دقة اسم المكان ووصفه وصوره وأسعاره وساعات '
          'عمله ووسائل تواصله وعن امتلاكه حق استخدام ما ينشره. يمكن تعديل صفحة '
          'مكان أو إيقافها إذا كانت معلوماتها مضللة أو مخالفة.',
    ),
    InfoSection(
      'الموقع والأماكن القريبة',
      'ترتيب الأماكن القريبة يعتمد على موقع الجهاز وقد تختلف المسافة قليلاً، '
          'ورفض مشاركة الموقع لا يقيّد باقي الدليل.',
    ),
    InfoSection(
      'الملكية',
      'اسم دليل دمشق وشعاره وتصميم الموقع والتطبيق خاصة بالخدمة، ولا يجوز نسخ '
          'الدليل كاملاً أو إعادة نشره تجارياً دون إذن.',
    ),
    InfoSection(
      'الإعلانات',
      'قد تظهر إعلانات داخل الدليل، وظهور الإعلان لا يعني تزكية كاملة للمعلن '
          'إلا إذا وُضح ذلك.',
    ),
    InfoSection(
      'حدود المسؤولية',
      'الدليل يساعد على العثور على الأماكن ولا يضمن جودة ما يقدّمه المكان ولا '
          'دقة كل معلومة في كل وقت. الطلب والدفع والزيارة تتم بينك وبين المكان '
          'مباشرة. وبالقدر الذي يسمح به القانون، لا يتحمل الدليل خسارة غير مباشرة '
          'ناتجة عن استخدام الدليل أو تعذر الوصول إليه أو الاعتماد على معلومة في '
          'صفحة مكان.',
    ),
    InfoSection(
      'التعديل وإيقاف الخدمة',
      'يمكن تحديث الشروط أو إيقاف جزء من الخدمة للصيانة أو التطوير، ويظهر تاريخ '
          'آخر تحديث أعلى الصفحة.',
    ),
    InfoSection(
      'القانون والاختصاص والتواصل',
      'تخضع الشروط لقوانين الجمهورية العربية السورية، وتختص محاكم دمشق بالنظر '
          'في النزاعات الناشئة عنها ما لم يوجب القانون خلاف ذلك. لأي استفسار عن '
          'الشروط: info@dalildimashq.com.',
    ),
  ];

  static const termsEn = <InfoSection>[
    InfoSection(
      'The service',
      'Dalil Dimashq helps you find the restaurants, cafés, shops and services of '
          'Damascus through search, categories, regions, reviews, menus and '
          'stories. Place information is supplied by its owners or shown in the '
          'guide, and opening hours, prices or availability may change without '
          'notice. Continuing to use the service means accepting these terms, '
          'read together with the privacy policy.',
    ),
    InfoSection(
      'Your account',
      'You are responsible for the accuracy of your account data and for keeping '
          'your password safe, and you do not open an account in someone else’s '
          'name. An account may be suspended or closed for breaking these terms '
          'or harming the service or its users.',
    ),
    InfoSection(
      'Acceptable use',
      'Use the guide for lawful purposes. Publishing offensive, misleading or '
          'unlawful content, trying to break into the service, collecting user '
          'data without permission, or impersonating a place or a person is not '
          'allowed.',
    ),
    InfoSection(
      'Reviews and content',
      'Your review is yours, and you grant Dalil Dimashq a non-exclusive right to '
          'show it inside the service. Write about a real experience without '
          'insults or other people’s private information. Content that breaks '
          'these terms may be hidden or removed.',
    ),
    InfoSection(
      'Partners and place owners',
      'Sending a join request does not accept it automatically; it is reviewed '
          'before the account becomes a partner. A partner is responsible for the '
          'accuracy of the place name, description, photos, prices, opening hours '
          'and contacts, and for holding the right to use what they publish. A '
          'place page may be edited or stopped if its information is misleading '
          'or unlawful.',
    ),
    InfoSection(
      'Location and nearby places',
      'Ordering nearby places relies on the device location and distances may '
          'differ slightly; refusing to share your location does not restrict the '
          'rest of the guide.',
    ),
    InfoSection(
      'Ownership',
      'The Dalil Dimashq name, logo and the design of the site and app belong to '
          'the service; copying the whole guide or republishing it commercially '
          'without permission is not allowed.',
    ),
    InfoSection(
      'Advertising',
      'Ads may appear inside the guide, and an ad appearing does not mean a full '
          'endorsement of the advertiser unless that is made clear.',
    ),
    InfoSection(
      'Limits of responsibility',
      'The guide helps you find places and does not guarantee the quality of what '
          'a place offers or the accuracy of every piece of information at all '
          'times. Ordering, payment and visits happen directly between you and '
          'the place. To the extent the law allows, the guide is not liable for '
          'indirect loss caused by using it, being unable to reach it, or relying '
          'on information on a place page.',
    ),
    InfoSection(
      'Changes and downtime',
      'These terms may be updated, and part of the service may be stopped for '
          'maintenance or development; the last-updated date appears at the top '
          'of the page.',
    ),
    InfoSection(
      'Law, jurisdiction and contact',
      'These terms are governed by the laws of the Syrian Arab Republic, and the '
          'courts of Damascus hear disputes arising from them unless the law '
          'requires otherwise. For any question about the terms: '
          'info@dalildimashq.com.',
    ),
  ];
}
