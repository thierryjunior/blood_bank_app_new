import 'package:shared_preferences/shared_preferences.dart';
import 'offer_model.dart';

class OfferService {
  static const String key = 'offers_list_v1';

  Future<List<Offer>> getAllOffers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return Offer.decodeList(raw);
  }

  Future<void> saveAllOffers(List<Offer> offers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, Offer.encodeList(offers));
  }

  Future<void> addOffer(Offer offer) async {
    final list = await getAllOffers();
    list.add(offer);
    await saveAllOffers(list);
  }

  Future<void> updateOffer(Offer updatedOffer) async {
    final list = await getAllOffers();
    final index = list.indexWhere((o) => o.id == updatedOffer.id);
    if (index != -1) {
      list[index] = updatedOffer;
      await saveAllOffers(list);
    }
  }

  Future<void> deleteOffer(String offerId) async {
    final list = await getAllOffers();
    list.removeWhere((o) => o.id == offerId);
    await saveAllOffers(list);
  }

  Future<List<Offer>> getOffersByDonor(String donorId) async {
    final allOffers = await getAllOffers();
    return allOffers.where((o) => o.donorId == donorId).toList();
  }
}
