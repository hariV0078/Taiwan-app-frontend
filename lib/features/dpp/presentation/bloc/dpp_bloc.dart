import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/dpp_repository.dart';
import '../../data/models/dpp_model.dart';
import 'dpp_event.dart';
import 'dpp_state.dart';

class DppBloc extends Bloc<DppEvent, DppState> {
  final DppRepository _repository;

  DppBloc(this._repository) : super(DppInitial()) {
    on<DppLoadInspections>(_onLoadInspections);
    on<DppLoadDppById>(_onLoadDpp);
    on<DppSubmitQar>(_onSubmitQar);
    on<DppStartInspection>(_onStartInspection);
    on<DppGenerateAiSummary>(_onGenerateAiSummary);
    on<DppApproveInspection>(_onApprove);
  }

  Future<void> _onLoadInspections(DppLoadInspections event, Emitter<DppState> emit) async {
    emit(DppLoading());
    try {
      final list = await _repository.getInspections();
      emit(DppInspectionsLoaded(list));
    } catch (e) {
      emit(DppError(e.toString()));
    }
  }

  Future<void> _onLoadDpp(DppLoadDppById event, Emitter<DppState> emit) async {
    emit(DppLoading());
    try {
      final dpp = await _repository.getDppById(event.id);
      if (dpp != null) emit(DppDetailLoaded(dpp));
      else emit(const DppError('DPP not found'));
    } catch (_) {
      emit(const DppError('Failed to load DPP'));
    }
  }

  Future<void> _onSubmitQar(DppSubmitQar event, Emitter<DppState> emit) async {
    emit(DppLoading());
    try {
      final qar = QarModel(
        inspectionId: event.inspectionId,
        result: event.visualScore > 70 ? QarResult.approved : QarResult.rejected,
        visualInspectionScore: event.visualScore,
        samplingScore: event.samplingScore,
        quantityVariancePct: event.quantityVariance,
        packagingIntegrity: event.packagingOk,
        inspectorNotes: event.notes,
        submittedAt: DateTime.now(),
        inspectorSignature: 'BROKER-${DateTime.now().millisecondsSinceEpoch}',
      );
      await _repository.submitQar(event.inspectionId, qar);
      emit(const DppQarSubmitted('QAR submitted successfully. Escrow release initiated.'));
    } catch (_) {
      emit(const DppError('Failed to submit QAR'));
    }
  }

  Future<void> _onApprove(DppApproveInspection event, Emitter<DppState> emit) async {
    await _repository.approveInspection(event.inspectionId);
    add(DppLoadInspections());
  }

  Future<void> _onStartInspection(DppStartInspection event, Emitter<DppState> emit) async {
    await _repository.startInspection(event.inspectionId);
    add(DppLoadInspections());
  }

  Future<void> _onGenerateAiSummary(DppGenerateAiSummary event, Emitter<DppState> emit) async {
    emit(DppLoading());
    try {
      final summary = await _repository.generateAiQarSummary(
        visualScore: event.visualScore,
        samplingScore: event.samplingScore,
        variancePct: event.variancePct,
        integrityOk: event.integrityOk,
        materialType: event.materialType,
      );
      emit(DppAiSummaryGenerated(summary));
    } catch (_) {
      emit(const DppError('Failed to generate AI summary'));
    }
  }
}
