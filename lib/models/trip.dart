import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class Trip extends Equatable {
  const Trip(this.title, this.place, this.dates, this.icon, this.note);

  final String title;
  final String place;
  final String dates;
  final IconData icon;
  final String note;

  @override
  List<Object?> get props => [title, place, dates, icon, note];
}
