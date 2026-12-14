import 'package:flutter/material.dart';

import '../models/professional.dart';
import '../models/reservation.dart';
import '../services/reservation_service.dart';

class ReservationScreen extends StatefulWidget {
  final Professional professional;

  const ReservationScreen({super.key, required this.professional});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool isSaving = false;

  Future<void> selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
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
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (time != null && mounted) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  Future<void> confirmReservation() async {
    if (isSaving) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une date et une heure.'),
        ),
      );
      return;
    }

    final appointment = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );

    if (!appointment.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir une date et une heure futures.'),
        ),
      );
      return;
    }

    final reservation = Reservation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      professionalId: widget.professional.id,
      professionalName: widget.professional.name,
      category: widget.professional.category,
      clientName: nameController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
      description: descriptionController.text.trim(),
      date: appointment,
      time: selectedTime!.format(context),
      status: 'En attente',
    );

    setState(() {
      isSaving = true;
    });

    try {
      await ReservationService.addReservation(reservation);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('Réservation enregistrée avec succès !'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Erreur lors de la sauvegarde.'),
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
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réservation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(widget.professional.name),
                  subtitle: Text(widget.professional.category),
                  trailing: Text('${widget.professional.price} CAD/h'),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Informations du client',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom complet',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Veuillez saisir votre nom complet';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final phone = (value ?? '').replaceAll(
                    RegExp(r'[\s()+-]'),
                    '',
                  );

                  if (!RegExp(r'^\d{10,15}$').hasMatch(phone)) {
                    return 'Numéro de téléphone invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: 'Adresse',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir votre adresse';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description du problème',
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
              const SizedBox(height: 25),
              OutlinedButton.icon(
                onPressed: isSaving ? null : selectDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  selectedDate == null
                      ? 'Sélectionner une date'
                      : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: isSaving ? null : selectTime,
                icon: const Icon(Icons.access_time),
                label: Text(
                  selectedTime == null
                      ? 'Sélectionner une heure'
                      : selectedTime!.format(context),
                ),
              ),
              const SizedBox(height: 25),
              FilledButton.icon(
                onPressed: isSaving ? null : confirmReservation,
                icon: const Icon(Icons.check),
                label: Text(
                  isSaving ? 'Enregistrement...' : 'Confirmer la réservation',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
