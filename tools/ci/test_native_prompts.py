import unittest

from .check_native_prompts import check_source


class NativePromptTest(unittest.TestCase):
    def check(self, source, path="code/example.dm"):
        return check_source(path, source)

    def test_plain_and_multiline_calls(self):
        errors = self.check('/proc/example()\n\tvar/x = input(usr, "Текст") as text|null\n\talert(\n\t\tusr, "Вопрос")\n')
        self.assertEqual([(error.name, error.line) for error in errors], [("input", 2), ("alert", 3)])

    def test_nested_comments_and_strings_are_not_code(self):
        source = '''// input("a")
/* alert("a") /* input("b") */ alert("c") */
var/x = "input(usr) and 'alert()'"
var/y = 'icons/input(alert).dmi'
var/z = "escaped \\" input(usr) \\""
'''
        self.assertEqual(self.check(source), [])

    def test_raw_multiline_and_custom_delimiters(self):
        source = '''var/a = @"input(usr) [alert(usr)]"
var/b = @{"alert("quoted") [input(usr)]"}
var/c = @(END)input("quoted") [alert()]END
var/d = {"input("quoted")
alert(usr)"}
'''
        self.assertEqual(self.check(source), [])

    def test_executable_interpolation_is_checked(self):
        source = '''var/a = "Ответ: [input(usr, "[list("вопрос")[1]]") as text]"
var/b = {"Ответ: [alert(usr, "Вопрос")]"}
'''
        self.assertEqual([error.name for error in self.check(source)], ["input", "alert"])

    def test_comments_in_interpolation_are_skipped(self):
        source = '''var/a = "[list(/* input(usr) /* ] */ */ 1, alert(usr, "Вопрос"))[1]]"
'''
        self.assertEqual([error.name for error in self.check(source)], ["alert"])

    def test_multiline_preserves_line_numbers(self):
        source = '''var/a = {"Текст
input(usr)
[input(usr, "Вопрос") as text]
"}
alert(usr)
'''
        self.assertEqual([error.line for error in self.check(source)], [3, 5])

    def test_explicit_upload_types_are_allowed(self):
        for upload in ("file", "icon", "sound"):
            for types in (upload, f"null|{upload}", f"{upload} | null", f"text | {upload} | null"):
                with self.subTest(types=types):
                    self.assertEqual(self.check(f'var/x = input(usr, "Файл") as {types}'), [])

    def test_upload_words_elsewhere_do_not_exempt_input(self):
        source = '''var/file = input(usr, "as file") as text
var/icon = input(usr, "Значок") as anything in list(file, sound)
var/x = input(usr, "Выбор") as null|anything // as file
'''
        self.assertEqual(len(self.check(source)), 3)

    def test_upload_with_nested_arguments_and_comments(self):
        source = '''var/x = input(usr,
    "Загрузить [pick("этот", "другой")] файл (ogg)",
    make_title(list("a", "b"))) /* комментарий */ as null |
    sound
'''
        self.assertEqual(self.check(source), [])

    def test_new_native_calls_inside_upload_arguments_are_checked(self):
        source = 'var/x = input(usr, input(usr, "Имя") as text) as file'
        self.assertEqual([error.name for error in self.check(source)], ["input"])

    def test_member_calls_typepaths_and_helper_names_are_not_native(self):
        source = '''/datum/example/proc/alert()
    object.alert()
    object . alert()
    object:input()
    object?.alert()
    object?:input()
    tgui_alert(usr, "ОК")
    tgui_input_text(usr, "Текст")
    var/obj/input = new /obj/input()
'''
        self.assertEqual(self.check(source), [])

    def test_every_supported_fallback_is_allowed(self):
        cases = {
            "alert": ("tgui_alert", "alert(usr, message, title, buttons[1])"),
            "checkboxes": ("tgui_input_checkboxes", "input(usr) as anything in items"),
            "color": ("tgui_input_color", "input(usr) as color"),
            "list": ("tgui_input_list", "input(usr) as anything in items"),
            "number": ("tgui_input_number", "input(usr) as num"),
            "text": ("tgui_input_text_raw", "input(usr) as text"),
        }
        for filename, (procedure, call) in cases.items():
            with self.subTest(filename=filename):
                self.assertEqual(self.check(
                    f"/proc/{procedure}()\n\t{call}\n",
                    path=f"code/modules/tgui_input/{filename}.dm",
                ), [])
        self.assertEqual(self.check(
            "/proc/complete_native_color_input()\n\tinput(usr) as color\n",
            path="code/modules/tgui_input/color.dm",
        ), [])

    def test_fallback_does_not_exempt_other_procedures(self):
        source = '''/proc/tgui_input_text_raw()
    input(usr) as text
/proc/new_feature()
    input(usr) as text
'''
        errors = self.check(source, path="code/modules/tgui_input/text.dm")
        self.assertEqual([error.line for error in errors], [4])

    def test_same_name_outside_fallback_file_is_checked(self):
        self.assertEqual(len(self.check('/proc/tgui_input_text_raw()\n\tinput(usr) as text')), 1)

    def test_windows_paths_and_tools(self):
        for path in ("tools/test.dm", "citadel/tools/test.dm", r"tools\nested\test.dm"):
            with self.subTest(path=path):
                self.assertEqual(self.check("input(usr) as text", path=path), [])
        self.assertEqual(len(self.check("input(usr) as text", path="code/tools.dm")), 1)
        self.assertEqual(self.check(
            "/proc/tgui_input_list()\n\tinput(usr) as anything in items",
            path=r"code\modules\tgui_input\list.dm",
        ), [])

    def test_preprocessor_messages_are_not_code_but_macro_bodies_are(self):
        source = '''#warn Don't call input() or alert()
#error Don't call input() or alert()
#define PROMPT(USER) input(USER, "Вопрос") as text
'''
        self.assertEqual([error.line for error in self.check(source)], [3])

    def test_explicit_continuation_between_name_and_parenthesis(self):
        source = 'var/x = input \\\n    (usr, "Вопрос") as text\n'
        self.assertEqual([error.line for error in self.check(source)], [1])

    def test_ternary_does_not_hide_native_call(self):
        source = 'var/x = condition ? "Отмена" : input(usr, "Вопрос") as text'
        self.assertEqual([error.name for error in self.check(source)], ["input"])

    def test_unclosed_call_is_not_silently_exempted(self):
        self.assertEqual(len(self.check('input(usr, "Файл" as file')), 1)


if __name__ == "__main__":
    unittest.main()
