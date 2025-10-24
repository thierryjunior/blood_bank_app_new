import 'package:shared_preferences/shared_preferences.dart';
import 'donor_model.dart';

class DonorService {
  static const String key = 'donors_list_v1';

  Future<List<Donor>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return Donor.decodeList(raw);
  }

  Future<void> saveAll(List<Donor> donors) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, Donor.encodeList(donors));
  }

  Future<void> addDonor(Donor donor) async {
    final list = await getAll();
    // Empêche les doublons basés sur l'ID (simple vérification)
    if (!list.any((d) => d.id == donor.id)) {
      list.add(donor);
      await saveAll(list);
    }
  }

  // Optionnel: Mettre à jour un donneur
  Future<void> updateDonor(Donor updatedDonor) async {
    final list = await getAll();
    final index = list.indexWhere((d) => d.id == updatedDonor.id);
    if (index != -1) {
      list[index] = updatedDonor;
      await saveAll(list);
    }
  }

  // Optionnel: Supprimer un donneur
  Future<void> deleteDonor(String donorId) async {
    final list = await getAll();
    list.removeWhere((d) => d.id == donorId);
    await saveAll(list);
  }
}
