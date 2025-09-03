%{
#define QUESTION_END "---"
#define CARD_END     "+++"
#define MAX_ANSWER_LEN 1000

int questions = 0;
char answer[MAX_ANSWER_LEN] = {0};
int answer_len = 0;

void handle_question();
void handle_answer();
%}

any                  (.|\n)
line_end             (\r\n|\n)

%%

^###.*\?{line_end}   handle_question();
{any}                handle_answer();

%%

void handle_question() {
    if(questions) {
        answer[answer_len] = 0;
        printf("%s", answer);
        printf(CARD_END "\n");
        answer_len = 0;
    }
    printf("%s", yytext);
    printf(QUESTION_END "\n");
    ++questions;
}

void handle_answer() {
    if(questions) {
        if(answer_len < MAX_ANSWER_LEN - 1) {
            answer[answer_len++] = yytext[0];
        } else {
            fprintf(stderr, "Answer too long for buffer, increase MAX_ANSWER_LEN (message may repeat)\n");
        }
    }
}

int main(int argc, char **argv) {
    yylex(); // need only be called once, because no return
    fprintf(stderr, "Questions: %d\n", questions);
    return 0;
}

int yywrap() {
    if(questions) {
        answer[answer_len] = 0;
        printf("%s", answer);
    }
    return 1;
}