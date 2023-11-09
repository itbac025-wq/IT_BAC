import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:dry_material/tool/api.dart';

class testAPI extends StatefulWidget {
  const testAPI({Key? key}) : super(key: key);

  @override
  State<testAPI> createState() => _testAPIState();
}



class _testAPIState extends State<testAPI> {
  List<dynamic> timeList = [];
  List<dynamic> matList = [];
  //TODO - API Function--------------------------------------------------------------------------------
  Future<void> getPlan() async {
    try {
      Response response;
      Dio dio = Dio();
      dio.options.baseUrl = apiLink.urlAPI;
      // dio.options.connectTimeout = ToolUtility.timeout;
      // dio.options.receiveTimeout = ToolUtility.timeout;
      FormData formData = FormData.fromMap({});
      response = await dio.post("getPlan", data: formData);
      var res = response.data;
      // print("${res}");
setState(() {
  timeList.clear();
  matList.clear();
});
      String time = "X";


      for (var i in res){
        for (var a in i){
          if(a["Plan_Dry_Material"].toString().trim() != time.trim()){
            timeList.add(a["Plan_Dry_Material"].toString());
          }
            setState(() {
              time = a["Plan_Dry_Material"].toString();
            });
        }
      }

      print("dryList : "  );
      for (var t in timeList){
        print(t);
      }


      print("matList : "  );
      for (var t in matList){
        print(t);
      }


      //return;
    } on DioError catch (e) {
      print(e);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () async {
          await getPlan();
        },
        child: Center(
          child: Container(
              color: Colors.lightGreen,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("Call API"),
              )),
        ),
      ),
    );
  }
}
