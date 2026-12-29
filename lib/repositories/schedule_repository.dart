import 'package:calendar_scheduler/models/schedule_model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ScheduleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // 현재 로그인된 사용자 전용 일정 컬렉션 참조
  CollectionReference<Map<String, dynamic>> get _userScheduleCollection {
    final uid = _firebaseAuth.currentUser?.uid;
    if (uid == null) {
      throw Exception('User is not logged in!');
    }
    return _firestore.collection('users').doc(uid).collection('schedule');
  }

  // 특정 날짜의 일정 목록 조회
  Future<List<ScheduleModel>> getSchedules({
    required DateTime date,
  }) async {
    final dateString =
        '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';

    final snapshot = await _userScheduleCollection
        .where('date', isEqualTo: dateString)
        .get();

    return snapshot.docs
        .map((doc) => ScheduleModel.fromJson(json: doc.data()))
        .toList();
  }

  // 백업용으로 현재 사용자의 모든 일정 한 번에 조회
  Future<List<ScheduleModel>> getAllSchedules() async {
    final snapshot = await _userScheduleCollection.get();

    return snapshot.docs
        .map((doc) => ScheduleModel.fromJson(json: doc.data()))
        .toList();
  }

  // 현재 사용자의 모든 일정을 실시간 스트림(snapshots)으로 구독
  Stream<List<ScheduleModel>> watchAllSchedules() {
    return _userScheduleCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ScheduleModel.fromJson(json: doc.data()))
          .toList();
    });
  }

  // 새 일정 생성 후 발급된 ID 반환
  Future<String> createSchedule({
    required ScheduleModel schedule,
  }) async {
    // Firestore 문서 ID를 먼저 생성해 모델의 id와 문서 ID 일치
    final docRef = _userScheduleCollection.doc();
    final newSchedule = schedule.copyWith(id: docRef.id);

    await docRef.set(newSchedule.toJson());
    return docRef.id;
  }

  // 문서 ID를 유지한 채 일정 내용 업데이트
  Future<void> updateSchedule({
    required ScheduleModel schedule,
  }) async {
    await _userScheduleCollection.doc(schedule.id).set(schedule.toJson());
  }

  // 완료 여부 필드만 부분 업데이트
  Future<void> toggleScheduleDone({
    required String id,
    required bool isDone,
  }) async {
    await _userScheduleCollection.doc(id).update({'isDone': isDone});
  }

  // 일정 삭제
  Future<String> deleteSchedule({
    required String id,
  }) async {
    await _userScheduleCollection.doc(id).delete();
    return id;
  }

  // 회원탈퇴 시 현재 사용자의 모든 일정 데이터 삭제
  Future<void> deleteAllSchedules() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('schedule')
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}