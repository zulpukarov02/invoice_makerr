import '../../../data/docs/models/doc_status_im.dart';

enum HomeStatusFilterIM { all, unpaid, paid }

extension HomeStatusFilterX on HomeStatusFilterIM {
  String titleInvoices() {
    switch (this) {
      case HomeStatusFilterIM.all:
        return 'All invoices';
      case HomeStatusFilterIM.unpaid:
        return 'Unpaid';
      case HomeStatusFilterIM.paid:
        return 'Paid';
    }
  }

  String titleEstimates() {
    switch (this) {
      case HomeStatusFilterIM.all:
        return 'All estimates';
      case HomeStatusFilterIM.unpaid:
        return 'Unpaid';
      case HomeStatusFilterIM.paid:
        return 'Paid';
    }
  }

  bool matchStatus(DocStatusIM s) {
    switch (this) {
      case HomeStatusFilterIM.all:
        return true;
      case HomeStatusFilterIM.unpaid:
        return s == DocStatusIM.unpaid;
      case HomeStatusFilterIM.paid:
        return s == DocStatusIM.paid;
    }
  }
}
