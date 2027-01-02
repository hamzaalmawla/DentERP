import 'exam_model_views.dart';
import 'gum_model.dart';
import 'mouth_model.dart';
import 'tooth_model.dart';
import 'tooth_model_provider.dart';
import 'tooth_model_view.dart';

/// The only way from the app into the 3D engine. `tooth_model_provider.dart` imports this file
/// `deferred`, so the web app downloads the engine when a 3D page is first opened and not before
/// the login. Nothing else in the app may import the files behind it: `deferred_engine_test.dart`
/// checks it.
Future<ToothModelBuilder> loadToothScene() async => toothModelBuilder(await ToothModel.load());

ToothModelBuilder toothModelBuilder(ToothModel model) =>
    ({required codes, required findings, selected, onTooth}) => ToothModelView(
      model: model,
      codes: codes,
      findings: findings,
      selected: selected,
      onTooth: onTooth,
    );

Future<MouthModelBuilder> loadMouthScene() async => _mouthModelBuilder(await MouthModel.load());

MouthModelBuilder _mouthModelBuilder(MouthModel model) =>
    ({required area, required findings, onArea}) =>
        MouthModelView(model: model, area: area, findings: findings, onArea: onArea);

Future<GumModelBuilder> loadGumScene() async => _gumModelBuilder(await GumModel.load());

GumModelBuilder _gumModelBuilder(GumModel model) =>
    ({required tooth, required lingual, required plaque, required calculus}) => GumModelView(
      model: model,
      tooth: tooth,
      lingual: lingual,
      plaque: plaque,
      calculus: calculus,
    );
