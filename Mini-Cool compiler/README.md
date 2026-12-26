# مشروع Mini-Cool

| الفولدر | المطلوب | البرنامج الناتج |
|---|---|---|
| `Assignment1_Scanner` | Flex scanner | `scanner` |
| `Assignment2_Parser` | Bison parser | `parser` |
| `Assignment3_Interpreter` | AST + interpreter | `parser` |

كل فولدر مستقل بذاته ويتسلم لوحده.

## التشغيل
**Windows (cmd):** محتاج `gcc` (MinGW) و `flex` + `bison` (أو WinFlexBison)، ويكونوا في الـ PATH.

```
cd Assignment3_Interpreter
build.bat
parser.exe < tests\good.cl
tests\run_tests.bat
```

في Assignment 1 البرنامج اسمه `scanner.exe` والملف `tests\test.cl`.

**Linux:** `make` ثم `make test`.

> الاختبارات اتعملت على Linux (flex 2.6.4 و bison 3.8.2). ملفات `.bat` **ما اتجربتش على Windows**، فجربها على جهازك قبل التسليم.

## شرح للمناقشة

### 1. الـ Scanner (`scanner.l`)
- **Longest match:** علشان كده `<=` بتتقري token واحدة مش `<` و `=`، و `iffy` اسم مش `if`.
- **First rule:** لو قاعدتين طابقوا نفس الطول، الأولى تكسب. علشان كده الـ keywords قبل `{ID}`.
- **`(?i:while)`:** مش فارقة capital أو small. أما `t(?i:rue)` فبتجبر أول حرف بس يكون small.
- **`%x COMMENT`:** start condition للـ comments، ومعاه `comment_depth` علشان التداخل، لأن الـ regex ما بيعرفش يعد.
- **`%x STR`:** بيجمع الـ string في `str_buf`، و `str_error` بيحفظ **أول** خطأ بس ويكمل لحد نهاية الـ string.
- **`newline_pending`:** لما string ما تتقفلش، الخطأ بيتسجل على سطرها، والسطر بيزيد في النداء اللي بعده.

### 2. الـ Parser (`parser.y`)
- **الأولوية:** السطر اللي تحت في `%left` / `%nonassoc` أولويته أعلى. و `%nonassoc` بيخلي `a < b < c` خطأ.
- **`error ';'`:** لما يحصل خطأ، Bison بيرمي الـ tokens لحد `;` ويكمل. وبعدها بيسكت عن الأخطاء لحد ما يقرا 3 tokens صح.
- **`next_token()`:** بتطبع أخطاء الـ scanner وتعدها ومش بتبعتها للـ grammar.
- **ليه `PRINT` بتطلع قبل `IF`؟** لأن Bison bottom-up، والـ action بتتنفذ لما القاعدة كلها تخلص.

### 3. الـ Interpreter
| الملف | دوره |
|---|---|
| `parser.y` | يبني الشجرة |
| `ast.c` | ينشئ الـ nodes ويطبع الشجرة ويمسحها |
| `interp.c` | `eval` للتعبيرات، `exec` للأوامر، والـ symbol table |

- الـ `stmts` **right-recursive** علشان نربط `$1->next = $2` بسهولة.
- `assign` قاعدة لوحدها من غير `;` علشان الـ `for` يستخدمها.
- `%prec UMINUS` بيدي الـ unary minus أعلى أولوية.
- الـ `for`: ينفذ `init` مرة، وطول ما `cond` صح ينفذ `body` وبعدين `step`.
- أي خطأ syntax: نطبع `errors: N` من غير شجرة ولا تشغيل. وأي خطأ runtime يوقف البرنامج فوراً.

## قرارات أخدتها لما الورق ما حددش
راجعها، ولو الدكتور قال حاجة غيرها عدلها:

1. أسماء tokens العمليات المزدوجة `'=='` `'!='` `'<='` `'>='`، و `true`/`false` بيطلعوا `TRUE`/`FALSE`.
2. الـ float لازم أرقام على الناحيتين (`3.5`)، و `3.` أو `.5` النقطة فيهم تعتبر خطأ.
3. الـ string بتتطبع في الـ tokens وفي الشجرة بالـ escapes (`\n`) علشان تفضل في سطر واحد. وقت تشغيل `print` بتطلع عادي.
4. خطأ `condition is not a number` بياخد رقم سطر node الـ `if`/`for`، وده غالباً سطر `fi` أو `pool`، لأن الورق بيقول السطر وقت بناء الـ node.
5. **إضافة من عندي للحماية:** لو الكود متداخل أكتر من 3000 مستوى بيطلع `program is nested too deeply` بدل ما البرنامج يقع.
