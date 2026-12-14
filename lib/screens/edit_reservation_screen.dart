import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/reservation_service.dart';

class EditReservationScreen extends StatefulWidget {
  final Reservation reservation;

  const EditReservationScreen({super.key, required this.reservation});

  @override
  State<EditReservationScreen> createState() => _EditReservationScreenState();
}

class _EditReservationScreenState extends State<EditReservationScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController addressController;
  late TextEditingController descriptionController;

  late DateTime selectedDate;
  late TimeOfDay selectedTime;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    addressController = TextEditingController(text: widget.reservation.address);

    descriptionController = TextEditingController(
      text: widget.reservation.description,
    );

    selectedDate = widget.reservation.date;
    selectedTime = TimeOfDay.fromDateTime(selectedDate);
  }

  Future<void> selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final lastDate = today.add(const Duration(days: 365));

    final date = await showDatePicker(
      context: context,
      initialDate:
          selectedDate.isBefore(today) || selectedDate.isAfter(lastDate)
          ? today
          : selectedDate,
      firstDate: today,
      lastDate: lastDate,
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null && mounted) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  Future<void> saveChanges() async {
    if (isSaving) return;
    if (!formKey.currentState!.validate()) return;

    final appointment = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (!appointment.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choisissez une date et une heure futures.'),
        ),
      );
      return;
    }

    final updatedReservation = Reservation(
      id: widget.reservation.id,
      professionalId: widget.reservation.professionalId,
      professionalName: widget.reservation.professionalName,
      category: widget.reservation.category,
      clientName: widget.reservation.clientName,
      phone: widget.reservation.phone,
      address: addressController.text.trim(),
      description: descriptionController.text.trim(),
      date: appointment,
      time: selectedTime.format(context),
      status: widget.reservation.status,
    );

    setState(() {
      isSaving = true;
    });

    try {
      await ReservationService.updateReservation(updatedReservation);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Réservation modifiée avec succès !'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Erreur lors de la modification.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    addressController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier la réservation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(widget.reservation.professionalName),
                  subtitle: Text(widget.reservation.category),
                ),
              ),
              const SizedBox(height: 25),
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Adresse',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir une adresse';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 10) {
                    return 'Saisissez au moins 10 caractères';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: isSaving ? null : selectDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: isSaving ? null : selectTime,
                icon: const Icon(Icons.access_time),
                label: Text(selectedTime.format(context)),
              ),
              const SizedBox(height: 25),
              FilledButton.icon(
                onPressed: isSaving ? null : saveChanges,
                icon: const Icon(Icons.save),
                label: Text(
                  isSaving
                      ? 'Enregistrement...'
                      : 'Enregistrer les modifications',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
