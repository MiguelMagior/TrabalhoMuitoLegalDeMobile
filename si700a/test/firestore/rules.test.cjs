const { readFileSync } = require('node:fs');
const { test } = require('node:test');
const assert = require('node:assert/strict');
const {
  assertFails, assertSucceeds, initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const {
  collection, collectionGroup, deleteDoc, doc, getDoc, getDocs, orderBy, query,
  serverTimestamp, setDoc, Timestamp, updateDoc,
} = require('firebase/firestore');

const timestamps = () => ({
  createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
});
const step = { name: 'Agachamento', detail: '3 séries' };
const plan = () => ({
  name: 'Força', category: 'strength', weekdays: [1, 5], steps: [step],
  alarmEnabled: false, ...timestamps(),
});
const session = () => ({
  planId: 'p1', title: 'Força', category: 'strength',
  startedAt: Timestamp.fromMillis(1000), endedAt: Timestamp.fromMillis(4000),
  durationSeconds: 2, completed: true, ...timestamps(),
});
const path = (uid, kind, id) => ['users', uid, kind, id];

test('Firestore Rules da Etapa 04', async (suite) => {
  const env = await initializeTestEnvironment({
    projectId: 'demo-si700',
    firestore: { rules: readFileSync('firestore.rules', 'utf8') },
  });
  suite.after(() => env.cleanup());
  const a = env.authenticatedContext('alice').firestore();
  const b = env.authenticatedContext('bob').firestore();
  const guest = env.unauthenticatedContext().firestore();
  const planPath = path('alice', 'workoutPlans', 'p1');
  const sessionPath = path('alice', 'workoutSessions', 's1');

  await suite.test('dono cria, consulta, edita e exclui preservando o histórico', async () => {
    const planDoc = doc(a, ...planPath);
    const sessionDoc = doc(a, ...sessionPath);
    await assertSucceeds(setDoc(planDoc, {
      ...plan(), weekdays: [1, 2, 3, 4, 5, 6, 7], steps: Array(12).fill(step),
    }));
    await assertSucceeds(setDoc(sessionDoc, session()));
    const sessions = collection(a, ...sessionPath.slice(0, -1));
    const listed = await assertSucceeds(getDocs(query(sessions, orderBy('startedAt', 'desc'))));
    assert.equal(listed.size, 1);
    const plans = collection(a, ...planPath.slice(0, -1));
    assert.equal((await assertSucceeds(getDocs(query(plans, orderBy('name'))))).size, 1);
    await assertSucceeds(updateDoc(planDoc, { name: 'Novo nome', updatedAt: serverTimestamp() }));
    await assertSucceeds(deleteDoc(planDoc));
    const historical = await assertSucceeds(getDoc(sessionDoc));
    assert.equal(historical.data().title, 'Força');
    assert.equal(historical.data().planId, 'p1');
    await assertSucceeds(updateDoc(sessionDoc, { completed: false, updatedAt: serverTimestamp() }));
    await assertSucceeds(deleteDoc(sessionDoc));
  });

  await suite.test('visitante e outra conta não leem, listam ou escrevem', async () => {
    await assertSucceeds(setDoc(doc(a, ...planPath), plan()));
    await assertSucceeds(setDoc(doc(a, ...sessionPath), session()));
    for (const denied of [b, guest]) {
      for (const target of [planPath, sessionPath]) {
        const ref = doc(denied, ...target);
        await assertFails(getDoc(ref));
        await assertFails(getDocs(collection(denied, ...target.slice(0, -1))));
        await assertFails(deleteDoc(ref));
        await assertFails(updateDoc(ref, { updatedAt: serverTimestamp() }));
      }
      await assertFails(setDoc(doc(denied, ...path('alice', 'workoutPlans', 'p2')), plan()));
      await assertFails(setDoc(doc(denied, ...path('alice', 'workoutSessions', 's2')), session()));
    }
    await assertSucceeds(setDoc(doc(b, ...path('bob', 'workoutPlans', 'p1')), plan()));
    assert.equal((await assertSucceeds(getDocs(collection(b, 'users', 'bob', 'workoutPlans')))).size, 1);
    await assertFails(getDocs(collectionGroup(a, 'workoutPlans')));
    await assertFails(setDoc(doc(a, 'users', 'alice'), { password: 'test' }));
  });

  await suite.test('campos indevidos, tipos inválidos e mudanças históricas são recusados', async () => {
    const planDoc = doc(a, ...path('alice', 'workoutPlans', 'invalid'));
    const sessionDoc = doc(a, ...path('alice', 'workoutSessions', 'invalid'));
    for (const fields of [
      { uid: 'bob' }, { name: '' }, { weekdays: [1, 1] }, { weekdays: [8] },
      { alarmEnabled: 'false' }, { steps: Array(13).fill(step) }, { category: 'other' },
      { steps: [...Array(11).fill(step), { ...step, extra: true }] },
    ]) {
      await assertFails(setDoc(planDoc, { ...plan(), ...fields }));
    }
    for (const fields of [
      { uid: 'bob' }, { completed: false }, { durationSeconds: 4 }, { durationSeconds: '2' },
      { endedAt: Timestamp.fromMillis(0) }, { createdAt: Timestamp.fromMillis(0) },
    ]) {
      await assertFails(setDoc(sessionDoc, { ...session(), ...fields }));
    }
    await assertFails(updateDoc(doc(a, ...sessionPath), { title: 'Alteração histórica', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(a, ...planPath), { createdAt: serverTimestamp(), updatedAt: serverTimestamp() }));
  });
});
