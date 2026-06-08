#!/usr/bin/env node
// Seed script – run AFTER emulators are up:
//   node seed_emulator.js
//
// Creates a demo admin user and sample Firestore data.

const { initializeApp } = require('firebase/app');
const {
  getAuth,
  connectAuthEmulator,
  createUserWithEmailAndPassword,
} = require('firebase/auth');
const {
  getFirestore,
  connectFirestoreEmulator,
  collection,
  addDoc,
  Timestamp,
} = require('firebase/firestore');

const app = initializeApp({
  apiKey: 'demo-clubman-api-key',
  projectId: 'demo-clubman',
});

const auth = getAuth(app);
const db = getFirestore(app);

connectAuthEmulator(auth, 'http://localhost:9099', { disableWarnings: true });
connectFirestoreEmulator(db, 'localhost', 8080);

async function seed() {
  console.log('Seeding emulator...');

  // ── Admin user ─────────────────────────────────────────────────────────────
  try {
    await createUserWithEmailAndPassword(auth, 'admin@clubman.local', 'clubman123');
    console.log('✓ Admin user created: admin@clubman.local / clubman123');
  } catch (e) {
    if (e.code === 'auth/email-already-in-use') {
      console.log('  Admin user already exists');
    } else throw e;
  }

  // ── Members ────────────────────────────────────────────────────────────────
  const members = [
    { memberId: 'CM-001', fullName: 'Rajesh Kumar', age: 45, mobileNumber: '9876543210', isActive: true, walletBalance: 500 },
    { memberId: 'CM-002', fullName: 'Priya Sharma', age: 38, mobileNumber: '9123456789', isActive: true, walletBalance: 200 },
    { memberId: 'CM-003', fullName: 'Anil Mehta', age: 52, mobileNumber: '9988776655', isActive: false, walletBalance: 0 },
  ];
  for (const m of members) {
    await addDoc(collection(db, 'members'), {
      ...m,
      joinedAt: Timestamp.fromDate(new Date('2024-01-15')),
      updatedAt: Timestamp.now(),
    });
    console.log(`✓ Member: ${m.fullName}`);
  }

  // ── Subscriptions ──────────────────────────────────────────────────────────
  await addDoc(collection(db, 'subscriptions'), {
    memberId: 'CM-001', memberName: 'Rajesh Kumar',
    amount: 100, status: 'Paid',
    dueDate: Timestamp.fromDate(new Date('2026-06-01')),
    paidAt: Timestamp.fromDate(new Date('2026-06-01')),
  });
  await addDoc(collection(db, 'subscriptions'), {
    memberId: 'CM-002', memberName: 'Priya Sharma',
    amount: 100, status: 'Pending',
    dueDate: Timestamp.fromDate(new Date('2026-06-01')),
  });
  await addDoc(collection(db, 'subscriptions'), {
    memberId: 'CM-003', memberName: 'Anil Mehta',
    amount: 100, status: 'Pending',
    dueDate: Timestamp.fromDate(new Date('2026-03-01')), // overdue
  });
  console.log('✓ Subscriptions seeded');

  // ── Liquor Items ───────────────────────────────────────────────────────────
  const items = [
    { name: 'Royal Stag', brand: 'Pernod Ricard', category: 'Whisky', mrpPrice: 850, clubPrice: 700, currentStock: 24, openingStock: 24, wastage: 0, unit: 'Bottle', isAvailable: true },
    { name: 'Kingfisher Strong', brand: 'United Breweries', category: 'Beer', mrpPrice: 130, clubPrice: 110, currentStock: 48, openingStock: 48, wastage: 0, unit: 'Can', isAvailable: true },
    { name: 'Old Monk', brand: 'Mohan Meakin', category: 'Rum', mrpPrice: 550, clubPrice: 450, currentStock: 12, openingStock: 12, wastage: 0, unit: 'Bottle', isAvailable: true },
    { name: 'Sula Sauvignon Blanc', brand: 'Sula Vineyards', category: 'Wine', mrpPrice: 700, clubPrice: 580, currentStock: 3, openingStock: 3, wastage: 0, unit: 'Bottle', isAvailable: true },
  ];
  for (const item of items) {
    await addDoc(collection(db, 'liquor_items'), item);
    console.log(`✓ Liquor: ${item.name}`);
  }

  // ── Guest Fee Rules ────────────────────────────────────────────────────────
  const zones = ['Cards Section', 'General'];
  const weekdayFees = {
    'Cards Section': { 1: 100, 2: 100, 3: 100, 4: 100, 5: 150, 6: 200, 7: 200 },
    'General':       { 1:  50, 2:  50, 3:  50, 4:  50, 5: 100, 6: 150, 7: 150 },
  };
  for (const zone of zones) {
    for (let day = 1; day <= 7; day++) {
      await addDoc(collection(db, 'guest_fee_rules'), {
        weekday: day,
        zone,
        fee: weekdayFees[zone][day],
      });
    }
  }
  console.log('✓ Guest fee rules seeded (all 14 rules)');

  // ── Amenities ──────────────────────────────────────────────────────────────
  const amenities = [
    { name: 'Swimming Pool', type: 'pool', totalSlots: 20, isActive: true },
    { name: 'Badminton Court', type: 'badminton', totalSlots: 4, isActive: true },
    { name: 'Guest Room', type: 'room', totalSlots: 5, isActive: true },
  ];
  for (const a of amenities) {
    await addDoc(collection(db, 'amenities'), a);
    console.log(`✓ Amenity: ${a.name}`);
  }

  console.log('\n🎉 Seed complete! You can now log in with:');
  console.log('   Email:    admin@clubman.local');
  console.log('   Password: clubman123');
}

seed().catch(console.error);
