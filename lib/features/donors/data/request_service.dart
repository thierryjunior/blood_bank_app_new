import 'package:shared_preferences/shared_preferences.dart';
import 'request_model.dart';

class RequestService {
  static const String key = 'requests_list_v1';

  Future<List<Request>> getAllRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return Request.decodeList(raw);
  }

  Future<void> saveAllRequests(List<Request> requests) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, Request.encodeList(requests));
  }

  Future<void> addRequest(Request request) async {
    final list = await getAllRequests();
    list.add(request);
    await saveAllRequests(list);
  }

  Future<void> updateRequest(Request updatedRequest) async {
    final list = await getAllRequests();
    final index = list.indexWhere((r) => r.id == updatedRequest.id);
    if (index != -1) {
      list[index] = updatedRequest;
      await saveAllRequests(list);
    }
  }

  Future<void> deleteRequest(String requestId) async {
    final list = await getAllRequests();
    list.removeWhere((r) => r.id == requestId);
    await saveAllRequests(list);
  }

  Future<List<Request>> getRequestsForDonor(String donorId) async {
    final allRequests = await getAllRequests();
    return allRequests.where((r) => r.donorId == donorId).toList();
  }

  Future<List<Request>> getRequestsByRequester(String requesterId) async {
    final allRequests = await getAllRequests();
    return allRequests.where((r) => r.requesterId == requesterId).toList();
  }
}
