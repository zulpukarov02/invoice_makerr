import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/settings/models/business_profile_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/doc_colors_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/template_first_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/template_second_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/template_third_im.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

abstract class DocTemplateIM {
  pw.Widget buildBody({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
    required String currency,
    required PdfPageFormat format,
  });

  pw.Widget? buildFooter({
    required DocModelIM doc,
    required BusinessProfileIM business,
    required ClientModelIM? client,
  });
}

class DocTemplateFactoryIM {
  static DocTemplateIM resolve(DocModelIM doc) {
    switch (doc.templateIndex) {
      case 1:
        return const TemplateSecondIM();
      case 2:
        return TemplateThirdIM(
          defaultPrimaryColor: kPrimaryColors[0],
          defaultStripeColor: kStripeColors[0],
        );
      case 3:
        return TemplateThirdIM(
          defaultPrimaryColor: kPrimaryColors[2],
          defaultStripeColor: kStripeColors[2],
        );
      case 4:
        return TemplateThirdIM(
          defaultPrimaryColor: kPrimaryColors[9],
          defaultStripeColor: kStripeColors[9],
        );
      default:
        return const TemplateFirstIM();
    }
  }
}
