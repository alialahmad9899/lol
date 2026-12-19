import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

const projectId = 'demo-rooh-rules';
let testEnvironment;

before(async () => {
  testEnvironment = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await testEnvironment.clearFirestore();
});

after(async () => {
  await testEnvironment.cleanup();
});

function signedIn(uid, email = uid + '@example.com') {
  return testEnvironment.authenticatedContext(uid, { email }).firestore();
}

async function seed(path, data) {
  await testEnvironment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await setDoc(doc(firestore, path), data);
  });
}

function profileData(uid, email = uid + '@example.com') {
  return {
    uid,
    email,
    displayName: uid,
    locale: 'ar',
    interests: ['وعي'],
    primaryGoal: 'فهم نفسي',
    age: 29,
    gender: 'prefer_not_to_say',
    city: 'روتردام',
    country: 'هولندا',
    preferredContentStyle: 'mixed',
    dailyTimeMinutes: 15,
    preferredTime: 'flexible',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    schemaVersion: 1,
  };
}

function enrollmentData(userId, courseId) {
  return {
    userId,
    courseId,
    status: 'active',
    completedLessonIds: [],
    progressPercent: 0,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  };
}

test('users can read only their own profile and cannot elevate privileges', async () => {
  const alice = signedIn('alice');
  const bob = signedIn('bob');

  await seed('users/alice', profileData('alice'));
  await seed('users/bob', profileData('bob'));

  const charlie = signedIn('charlie');
  await assertSucceeds(
    setDoc(doc(charlie, 'users/charlie'), profileData('charlie')),
  );
  await assertSucceeds(getDoc(doc(alice, 'users/alice')));
  await assertFails(getDoc(doc(bob, 'users/alice')));
  await assertFails(getDocs(collection(alice, 'users')));

  await assertFails(
    updateDoc(doc(alice, 'users/alice'), {
      email: 'attacker@example.com',
      updatedAt: serverTimestamp(),
    }),
  );

  await assertFails(
    updateDoc(doc(alice, 'users/alice'), {
      isAdmin: true,
      updatedAt: serverTimestamp(),
    }),
  );

  await assertSucceeds(
    updateDoc(doc(alice, 'users/alice'), {
      displayName: 'علي',
      primaryGoal: 'تنمية الوعي',
      age: 34,
      city: 'أمستردام',
      preferredTime: 'evening',
      updatedAt: serverTimestamp(),
    }),
  );

  await assertFails(
    updateDoc(doc(alice, 'users/alice'), {
      age: 12,
      updatedAt: serverTimestamp(),
    }),
  );

  await assertSucceeds(
    updateDoc(doc(alice, 'users/alice'), {
      age: deleteField(),
      gender: deleteField(),
      city: deleteField(),
      country: deleteField(),
      preferredContentStyle: deleteField(),
      dailyTimeMinutes: deleteField(),
      preferredTime: deleteField(),
      updatedAt: serverTimestamp(),
    }),
  );

  const clearedProfile = await getDoc(doc(alice, 'users/alice'));
  for (const field of [
    'age',
    'gender',
    'city',
    'country',
    'preferredContentStyle',
    'dailyTimeMinutes',
    'preferredTime',
  ]) {
    if (field in clearedProfile.data()) {
      throw new Error(`Expected optional profile field ${field} to be deleted.`);
    }
  }
});

test('only an existing administrator can access admin-managed collections', async () => {
  const admin = signedIn('admin');
  const regularUser = signedIn('alice');

  await seed('admins/admin', { createdBy: 'owner' });
  await seed('users/alice', profileData('alice'));

  await assertSucceeds(getDocs(collection(admin, 'users')));
  await assertFails(getDocs(collection(regularUser, 'users')));
  await assertSucceeds(getDoc(doc(admin, 'admins/admin')));
  await assertFails(getDoc(doc(regularUser, 'admins/admin')));
  await assertFails(setDoc(doc(regularUser, 'admins/alice'), {}));

  await assertSucceeds(
    setDoc(doc(admin, 'categories/awareness'), {
      title: 'وعي',
      description: 'التصنيف الأساسي',
      sortOrder: 1,
    }),
  );
  await assertFails(
    setDoc(doc(regularUser, 'categories/unauthorized'), {
      title: 'غير مصرح',
      description: '',
      sortOrder: 2,
    }),
  );
});

test('users can save and complete published content only in their own library', async () => {
  const alice = signedIn('alice');
  const bob = signedIn('bob');

  await seed('content_items/published-item', {
    title: 'جلسة التنفس',
    status: 'published',
  });
  await seed('content_items/draft-item', {
    title: 'مسودة',
    status: 'draft',
  });

  await assertSucceeds(
    setDoc(doc(alice, 'users/alice/savedContent/published-item'), {
      contentId: 'published-item',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(doc(alice, 'users/alice/savedContent/draft-item'), {
      contentId: 'draft-item',
      createdAt: serverTimestamp(),
    }),
  );
  await assertFails(
    getDoc(doc(bob, 'users/alice/savedContent/published-item')),
  );

  await assertSucceeds(
    setDoc(doc(alice, 'users/alice/contentProgress/published-item'), {
      contentId: 'published-item',
      completed: true,
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(
    setDoc(doc(alice, 'users/alice/contentProgress/draft-item'), {
      contentId: 'draft-item',
      completed: true,
      completedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test('free courses permit self-enrollment while paid lessons require active access', async () => {
  const alice = signedIn('alice');
  const bob = signedIn('bob');

  await seed('courses/free-course', {
    title: 'مقدمة مجانية',
    status: 'published',
    isFree: true,
    price: 0,
    currency: 'USD',
  });
  await seed('courses/paid-course', {
    title: 'الكورس المتقدم',
    status: 'published',
    isFree: false,
    price: 40,
    currency: 'USD',
  });
  await seed('courses/paid-course/lessons/lesson-1', {
    title: 'الدرس الأول',
    body: 'نص الدرس',
  });

  await assertSucceeds(
    setDoc(doc(alice, 'users/alice/enrollments/free-course'), {
      ...enrollmentData('alice', 'free-course'),
    }),
  );
  await assertFails(
    setDoc(doc(alice, 'users/alice/enrollments/paid-course'), {
      ...enrollmentData('alice', 'paid-course'),
    }),
  );
  await assertFails(getDoc(doc(alice, 'courses/paid-course')));
  await assertFails(
    getDoc(doc(alice, 'courses/paid-course/lessons/lesson-1')),
  );

  await seed(
    'users/alice/enrollments/paid-course',
    enrollmentData('alice', 'paid-course'),
  );
  await assertFails(
    getDoc(doc(alice, 'courses/paid-course/lessons/lesson-1')),
  );
  await assertFails(
    getDoc(doc(bob, 'courses/paid-course/lessons/lesson-1')),
  );
});

test('program days remain locked until the user enrolls in a free published program', async () => {
  const alice = signedIn('alice');

  await seed('programs/free-challenge', {
    title: 'تحدي 7 أيام',
    status: 'published',
    isFree: true,
    price: 0,
  });
  await seed('programs/free-challenge/days/day-1', {
    dayNumber: 1,
    title: 'راقب أفكارك',
  });
  await seed('programs/paid-challenge', {
    title: 'برنامج متقدم',
    status: 'published',
    isFree: false,
    price: 20,
  });

  await assertFails(
    getDoc(doc(alice, 'programs/free-challenge/days/day-1')),
  );
  await assertSucceeds(
    setDoc(doc(alice, 'users/alice/programEnrollments/free-challenge'), {
      userId: 'alice',
      programId: 'free-challenge',
      status: 'active',
      completedDayIds: [],
      progressPercent: 0,
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertSucceeds(
    getDoc(doc(alice, 'programs/free-challenge/days/day-1')),
  );
  await assertFails(getDoc(doc(alice, 'programs/paid-challenge')));
  await assertFails(
    setDoc(doc(alice, 'users/alice/programEnrollments/paid-challenge'), {
      userId: 'alice',
      programId: 'paid-challenge',
      status: 'active',
      completedDayIds: [],
      progressPercent: 0,
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test('new profiles can record the supported legal consent version', async () => {
  const user = signedIn('consenting-user');
  const acceptedProfile = profileData('consenting-user');
  acceptedProfile.acceptedLegalVersion = '1.0';
  acceptedProfile.acceptedLegalAt = serverTimestamp();
  await assertSucceeds(setDoc(doc(user, 'users/consenting-user'), acceptedProfile));

  const invalidUser = signedIn('invalid-consent-user');
  const invalidProfile = profileData('invalid-consent-user');
  invalidProfile.acceptedLegalVersion = '9.9';
  invalidProfile.acceptedLegalAt = serverTimestamp();
  await assertFails(setDoc(doc(invalidUser, 'users/invalid-consent-user'), invalidProfile));
});

test('users can delete only their own profile, enrollments, and admin membership', async () => {
  const alice = signedIn('alice');
  const bob = signedIn('bob');

  await seed('users/alice', profileData('alice'));
  await seed('users/alice/savedContent/saved-1', {
    contentId: 'saved-1',
    createdAt: new Date(),
  });
  await seed('users/alice/contentProgress/progress-1', {
    contentId: 'progress-1',
    completed: true,
    completedAt: new Date(),
    updatedAt: new Date(),
  });
  await seed('users/alice/enrollments/course-1', enrollmentData('alice', 'course-1'));
  await seed('users/alice/programEnrollments/program-1', {
    userId: 'alice',
    programId: 'program-1',
    status: 'active',
    completedDayIds: [],
    progressPercent: 0,
    createdAt: new Date(),
    updatedAt: new Date(),
  });
  await seed('admins/alice', { createdBy: 'owner' });

  await assertSucceeds(deleteDoc(doc(alice, 'admins/alice')));
  await assertFails(deleteDoc(doc(bob, 'admins/alice')));
  await assertSucceeds(deleteDoc(doc(alice, 'users/alice/savedContent/saved-1')));
  await assertSucceeds(deleteDoc(doc(alice, 'users/alice/contentProgress/progress-1')));
  await assertSucceeds(deleteDoc(doc(alice, 'users/alice/enrollments/course-1')));
  await assertSucceeds(deleteDoc(doc(alice, 'users/alice/programEnrollments/program-1')));
  await assertFails(deleteDoc(doc(bob, 'users/alice')));
  await assertSucceeds(deleteDoc(doc(alice, 'users/alice')));
});

test('manual payment requests remain disabled in the free first release', async () => {
  const alice = signedIn('alice');
  await assertFails(
    setDoc(doc(alice, 'paymentRequests/request-1'), {
      userId: 'alice',
      courseId: 'paid-course',
      courseTitle: 'كورس مؤجل',
      amount: 40,
      currency: 'USD',
      transferReference: 'SC-2026-1125',
      status: 'pending',
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
  await assertFails(getDocs(collection(alice, 'paymentRequests')));
});


test('administrator activity logs are private, actor-bound, and append-only', async () => {
  const admin = signedIn('admin');
  const alice = signedIn('alice');

  await seed('admins/admin', { createdBy: 'owner' });

  const validEntry = {
    actorUid: 'admin',
    action: 'create',
    entityPath: 'content_items',
    entityId: 'new-item',
    entityTitle: 'جلسة جديدة',
    summary: 'إضافة سجل جديد: جلسة جديدة',
    createdAt: serverTimestamp(),
  };

  await assertSucceeds(
    setDoc(doc(admin, 'admin_audit_logs/log-1'), validEntry),
  );
  await assertSucceeds(getDoc(doc(admin, 'admin_audit_logs/log-1')));
  await assertSucceeds(getDocs(collection(admin, 'admin_audit_logs')));

  await assertFails(getDoc(doc(alice, 'admin_audit_logs/log-1')));
  await assertFails(getDocs(collection(alice, 'admin_audit_logs')));
  await assertFails(
    setDoc(doc(alice, 'admin_audit_logs/forged'), {
      ...validEntry,
      actorUid: 'alice',
    }),
  );
  await assertFails(
    setDoc(doc(admin, 'admin_audit_logs/spoofed'), {
      ...validEntry,
      actorUid: 'alice',
    }),
  );
  await assertFails(
    setDoc(doc(admin, 'admin_audit_logs/invalid-action'), {
      ...validEntry,
      action: 'delete-everything',
    }),
  );
  await assertFails(
    updateDoc(doc(admin, 'admin_audit_logs/log-1'), {
      summary: 'تم التلاعب بالسجل',
    }),
  );
  await assertFails(deleteDoc(doc(admin, 'admin_audit_logs/log-1')));
});
