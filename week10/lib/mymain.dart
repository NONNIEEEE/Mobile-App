import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'model.dart';

class AddUserPage extends StatefulWidget {
  @override
  _AddUserPageState createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  List<UserModel> userList = [];
  final String baseUrl = "http://10.110.7.234:3000";

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future fetchData() async {
    var response = await http.get(Uri.parse("$baseUrl/emp"));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      setState(() {
        userList = data.map((e) => UserModel.fromJson(e)).toList();
      });
    }
  }

  Future deleteData(int id) async {
    await http.delete(Uri.parse("$baseUrl/delete/$id"));
    fetchData();
  }

  Future saveData(Map data, {int? id}) async {
    if (id == null) {
      await http.post(
        Uri.parse("$baseUrl/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
    } else {
      await http.put(
        Uri.parse("$baseUrl/update/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
    }
    fetchData();
  }

  void showForm({UserModel? user}) {
    TextEditingController name = TextEditingController(text: user?.name ?? "");
    TextEditingController email = TextEditingController(
      text: user?.email ?? "",
    );
    TextEditingController phone = TextEditingController(
      text: user?.phone ?? "",
    );
    TextEditingController address = TextEditingController(
      text: user?.address ?? "",
    );
    TextEditingController age = TextEditingController(text: user?.age ?? "");
    TextEditingController major = TextEditingController(
      text: user?.major ?? "",
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(user == null ? "Add User" : "Edit User"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: email,
                decoration: InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: phone,
                decoration: InputDecoration(labelText: "Phone"),
              ),
              TextField(
                controller: address,
                decoration: InputDecoration(labelText: "Address"),
              ),
              TextField(
                controller: age,
                decoration: InputDecoration(labelText: "Age"),
              ),
              TextField(
                controller: major,
                decoration: InputDecoration(labelText: "Major"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              saveData({
                "name": name.text,
                "email": email.text,
                "phone": phone.text,
                "address": address.text,
                "age": age.text,
                "major": major.text,
              }, id: user?.id);

              Navigator.pop(context);
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("DB Test")),
      body: ListView.builder(
        itemCount: userList.length,
        itemBuilder: (context, index) {
          var user = userList[index];
          return Card(
            child: ListTile(
              leading: Text(user.id.toString()),
              title: Text(user.name),
              subtitle: Text("${user.email}\nAge: ${user.age} | ${user.major}"),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.green),
                    onPressed: () => showForm(user: user),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteData(user.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () => showForm(),
      ),
    );
  }
}
