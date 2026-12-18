import 'package:flutter_bloc/flutter_bloc.dart';

/// The two ways to use GigConnect (register §2: Student and Poster).
enum AccountType { student, poster }

/// Holds the choice on design screen 02. Students are preselected, as in the design.
class AccountTypeCubit extends Cubit<AccountType> {
  AccountTypeCubit() : super(AccountType.student);

  void select(AccountType type) => emit(type);
}
