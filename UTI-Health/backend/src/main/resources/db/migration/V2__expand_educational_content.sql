UPDATE educational_content
SET content = 'A urinary tract infection happens when bacteria enter part of the urinary system and multiply. The bladder is the most common site, but infection can also involve the urethra, ureters, or kidneys.

Lower urinary tract infections often cause burning with urination, urgency, frequent urination, pressure or discomfort in the lower abdomen, cloudy urine, strong-smelling urine, or blood in the urine. A kidney infection can feel more severe and may include fever, chills, back or side pain, nausea, or vomiting.

This app helps you track patterns such as hydration, pain, fever, urine color, and medication status. It does not diagnose a UTI. If symptoms are new, severe, worsening, or unusual for you, contact a healthcare professional.'
WHERE title = 'What Is a UTI?';

UPDATE educational_content
SET content = 'UTI symptoms can be mild at first, but they deserve attention when they persist or cluster together. Common bladder symptoms include burning or pain while urinating, needing to urinate more often than usual, feeling urgency even when little urine comes out, lower belly discomfort, cloudy urine, strong odor, or blood in the urine.

Seek medical care promptly if you have fever, chills, back or side pain, vomiting, blood in urine, pregnancy, kidney disease, diabetes, a weakened immune system, or symptoms that are severe or concerning. These can point to a higher-risk infection or a possible kidney infection.

Tracking helps because a single symptom can be misleading. A pattern such as worsening pain, cloudy urine, low hydration, and fever is more useful than one isolated entry.'
WHERE title = 'Symptoms to Watch';

UPDATE educational_content
SET content = 'Hydration supports urinary health by helping dilute urine and encouraging regular urination. For many people, a practical target is to drink steadily across the day instead of trying to catch up all at once at night.

Use your daily water goal as a guide, then adjust with your clinician if you have heart, kidney, pregnancy, or fluid-restriction concerns. Urine color can also provide context: pale yellow often suggests better hydration, while dark yellow may mean you need more fluids. Cloudiness, blood, fever, or pain should not be treated as dehydration alone.

Small habits help: keep water visible, drink after waking, drink with meals, and add a check-in during long work or travel periods.'
WHERE title = 'Hydration Habits';

UPDATE educational_content
SET content = 'Do not wait if symptoms suggest a kidney infection or a higher-risk UTI. Contact a healthcare professional urgently for fever, chills, back or side pain, nausea, vomiting, blood in urine, pregnancy, kidney disease, diabetes, a weakened immune system, or symptoms in children or older adults.

Also seek care if symptoms do not improve, keep returning, or happen soon after antibiotics. Recurrent symptoms may need urine testing, culture, medication review, or evaluation for another cause.

Home tracking is useful for sharing timing and severity with your clinician, but it should not replace testing or treatment when symptoms are concerning.'
WHERE title = 'When To See a Doctor';

INSERT INTO educational_content(title, category, content, published)
SELECT 'Prevention Habits That Actually Help', 'Prevention',
'UTI prevention is mostly about lowering the chance that bacteria will stay and multiply in the urinary tract. Helpful habits include drinking fluids regularly, urinating when you feel the urge instead of holding for long periods, and paying attention to symptoms early.

For people prone to UTIs, clinicians may discuss individual risk factors such as sexual activity, menopause-related changes, pregnancy, urinary retention, kidney stones, catheter use, diabetes, or immune-system concerns. Prevention is not one-size-fits-all.

Avoid using leftover antibiotics or starting antibiotics without guidance. The right treatment depends on symptoms, history, and sometimes urine test results. Unnecessary antibiotics can cause side effects and contribute to resistance.', true
WHERE NOT EXISTS (SELECT 1 FROM educational_content WHERE title = 'Prevention Habits That Actually Help');

INSERT INTO educational_content(title, category, content, published)
SELECT 'Understanding Your Tracking Numbers', 'Health Tracking',
'Your dashboard score is a signal, not a diagnosis. Pain above 7, fever above 38 C, cloudy urine, frequent urination, and missed medication can raise the daily score because these patterns can matter clinically.

A low score does not guarantee there is no infection, and a high score does not prove one. The value is in trend: Are symptoms improving after hydration and treatment? Is fever appearing? Is pain escalating? Are alerts repeating?

When talking with a healthcare professional, share the timeline: when symptoms started, your highest temperature, whether urine looked cloudy or bloody, pain severity, medication timing, pregnancy status, and any kidney disease, diabetes, or recurrent UTI history.', true
WHERE NOT EXISTS (SELECT 1 FROM educational_content WHERE title = 'Understanding Your Tracking Numbers');

INSERT INTO educational_content(title, category, content, published)
SELECT 'UTIs, Pregnancy, and Higher-Risk Conditions', 'Risk Factors',
'Some situations need earlier medical attention. Pregnancy can make UTIs more clinically important, and symptoms can overlap with normal urinary changes. People with kidney disease, diabetes, recurrent UTIs, urinary retention, catheters, or weakened immune systems should be more cautious.

If you are pregnant and notice burning, urgency, blood in urine, fever, back pain, or symptoms that feel unusual, contact your obstetric or healthcare team promptly. If you have diabetes or kidney disease, do not rely only on home monitoring when symptoms are present.

Use the profile risk-factor section so the app can keep this context visible while you track daily changes.', true
WHERE NOT EXISTS (SELECT 1 FROM educational_content WHERE title = 'UTIs, Pregnancy, and Higher-Risk Conditions');

INSERT INTO educational_content(title, category, content, published)
SELECT 'After Treatment: What To Watch', 'Recovery',
'Many uncomplicated UTIs improve after appropriate treatment, but symptoms should be watched until they clearly settle. Track pain, fever, urine color, frequency, and whether medication was taken as directed.

Contact a healthcare professional if symptoms worsen, fever or back pain develops, vomiting occurs, blood appears in urine, or symptoms return soon after treatment. These patterns may need reassessment.

Finishing prescribed medication exactly as directed matters. Do not share antibiotics, save them for later, or stop early without medical guidance.', true
WHERE NOT EXISTS (SELECT 1 FROM educational_content WHERE title = 'After Treatment: What To Watch');
