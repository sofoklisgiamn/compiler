%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.h"

int token_counter=1;
int line=0;



struct alpha_token_t
{
	unsigned int numLine;
    unsigned int numToken;
	char* type;
	char* value;
	struct alpha_token_t* next;
};


struct alpha_token_t *head = NULL;






void insertNewNode(int numLine, char* type, char* value){
    struct alpha_token_t *newnode=(struct alpha_token_t *)malloc(sizeof(struct alpha_token_t));
    newnode->numLine=numLine;
    newnode->type=malloc(strlen(type)+1);
    newnode->value=malloc(strlen(value)+1);
    strcpy(newnode->type,type);
    strcpy(newnode->value,value);
    newnode->numToken=token_counter++;
    newnode->next=NULL;
    if(head==NULL){
        head = newnode;
	    return;
    }
    struct alpha_token_t *curr = head;
	while (curr->next != NULL){
		curr = curr->next;
	}
	curr->next = newnode;
}

void printList() {
    struct alpha_token_t *tmp = head;

    while (tmp != NULL) {  
        if (strcmp(tmp->value, " ") == 0) {
            printf("%3d: #%3d \t\t\t\t %s\n", tmp->numLine, tmp->numToken, tmp->type);
        } else {
            printf("%3d: #%3d [\"%s\"] \t\t %s\n", tmp->numLine, tmp->numToken, tmp->value, tmp->type);
        }
        tmp = tmp->next;
    }
    printf("\n");
}


%}




%option noyywrap
%option yylineno


WHITE_SPACES   [\t' '\r '\n]*                   
NEW_LINE	"\n"
TAB         "\t
OTHER		.


ID		[a-zA-Z][a-zA-Z_0-9]*

IF 	    	"if"
ELSE		"else"
WHILE 		"while"
FOR	    	"for"
FUNCTION	"function"
RETURN 		"return"
BREAK	  	"break"
CONTINUE	"continue"
AND		    "and"
NOT	    	"not"
OR	     	"or"
LOCAL	  	"local"
TRUE	   	"true"
FALSE	  	"false"
NIL		    "nil"

EQUAL	  	"=="
NEQUAL		"!="

PPLUS		"++"
MMINUS		"--"


PLUS	   	"+"
ASSIGN		"="
MINUS	  	"-"
MULTI	  	"*"
DIV		    "/"
MOD	    	"%"




GREATER		">"
LESS		"<"


GREATER_EQUAL	">="
LESS_EQUAL	    "<="



INTCONST		[0-9]+
REALNUM		[0-9]+"."[0-9]+

STRING		\"([^\"\\]|\\.)*\"

LEFT_PARENTHESES	\(
RIGHT_PARENTHESES	\)

LEFT_BRACE	\{
RIGHT_BRACE	\}

LEFT_BRACKET	\[
RIGHT_BRACKET	\]


SEMICOLON	\;
COMMA		\,
DCOLON		\:\:
COLON		\:
DOTS		\.\.
DOT		\.




COMMENT		"//".*
MULTICOMMENT	"/*"([^*]|\*+[^*/])*\*+"/" 

%x NESTED_COMMENT


%%

{IF}          { insertNewNode(yylineno, "IF", yytext); return IF; }
{ELSE}        { insertNewNode(yylineno, "ELSE", yytext); return ELSE; }
{WHILE}       { insertNewNode(yylineno, "WHILE", yytext); return WHILE; }
{FOR}         { insertNewNode(yylineno, "FOR", yytext); return FOR; }
{FUNCTION}    { insertNewNode(yylineno, "FUNCTION", yytext); return FUNCTION; }
{RETURN}      { insertNewNode(yylineno, "RETURN", yytext); return RETURN; }
{BREAK}       { insertNewNode(yylineno, "BREAK", yytext); return BREAK; }
{CONTINUE}    { insertNewNode(yylineno, "CONTINUE", yytext); return CONTINUE; }
{AND}         { insertNewNode(yylineno, "AND", yytext); return AND; }
{NOT}         { insertNewNode(yylineno, "NOT", yytext); return NOT; }
{OR}          { insertNewNode(yylineno, "OR", yytext); return OR; }
{LOCAL}       { insertNewNode(yylineno, "LOCAL", yytext); return LOCAL; }
{TRUE}        { insertNewNode(yylineno, "TRUE", yytext); return TRUE; }
{FALSE}       { insertNewNode(yylineno, "FALSE", yytext); return FALSE; }
{NIL}         { insertNewNode(yylineno, "NIL", yytext); return NIL; }

{EQUAL}       { insertNewNode(yylineno, "EQUAL", yytext); return EQUAL; }
{PPLUS}       { insertNewNode(yylineno, "PPLUS", yytext); return PPLUS; }
{MMINUS}      { insertNewNode(yylineno, "MMINUS", yytext); return MMINUS; }

{ASSIGN}      { insertNewNode(yylineno, "ASSIGN", yytext); return ASSIGN; }
{PLUS}        { insertNewNode(yylineno, "PLUS", yytext); return PLUS; }
{MINUS}       { insertNewNode(yylineno, "MINUS", yytext); return MINUS; }
{MULTI}       { insertNewNode(yylineno, "MULTI", yytext); return MULTI; }
{DIV}         { insertNewNode(yylineno, "DIV", yytext); return DIV; }
{MOD}         { insertNewNode(yylineno, "MOD", yytext); return MOD; }
{NEQUAL}      { insertNewNode(yylineno, "NEQUAL", yytext); return NEQUAL; }

{GREATER}         { insertNewNode(yylineno, "GREATER", yytext); return GREATER; }
{LESS}            { insertNewNode(yylineno, "LESS", yytext); return LESS; }

{GREATER_EQUAL}   { insertNewNode(yylineno, "GREATER_EQUAL", yytext); return GREATER_EQUAL; }
{LESS_EQUAL}      { insertNewNode(yylineno, "LESS_EQUAL", yytext); return LESS_EQUAL; }

{REALNUM}     { insertNewNode(yylineno, "REALNUM", yytext);  
                yylval.dbVal= atof(yytext);
                return REALNUM;
 }
{INTCONST}    { insertNewNode(yylineno, "INTCONST", yytext); 
                yylval.intVal = atoi(yytext); 
			    return INTCONST;
 }
{STRING}      {
    char *in, *out;
    int i = 0, j = 0;
    int len = strlen(yytext);

    in = (char *)malloc(len - 1); // -2 για τα quotes, +1 για \0
    out = (char *)malloc(len - 1);

    // Strip surrounding quotes: skip first and last
    strncpy(in, yytext + 1, len - 2);
    in[len - 2] = '\0'; // null-terminate

    for (i = 0; i < strlen(in); i++) {
        if (in[i] == '\\' && in[i + 1] == 'n') {
            out[j++] = '\n'; i++;
        } else if (in[i] == '\\' && in[i + 1] == 't') {
            out[j++] = '\t'; i++;
        } else if (in[i] == '\\' && in[i + 1] == 'r') {
            out[j++] = '\r'; i++;
        } else {
            out[j++] = in[i];
        }
    }

    out[j] = '\0';

    yylval.strVal = strdup(out); // store string
    insertNewNode(yylineno, "STRING", out);
    
    free(in);
    free(out);
    
    return STRING;
}

{LEFT_PARENTHESES}  { insertNewNode(yylineno, "LEFT_PARENTHESES", yytext); return LEFT_PARENTHESES; }
{RIGHT_PARENTHESES} { insertNewNode(yylineno, "RIGHT_PARENTHESES", yytext); return RIGHT_PARENTHESES; }

{LEFT_BRACE}        { insertNewNode(yylineno, "LEFT_BRACE", yytext); return LEFT_BRACE; }
{RIGHT_BRACE}       { insertNewNode(yylineno, "RIGHT_BRACE", yytext); return RIGHT_BRACE; }

{LEFT_BRACKET}      { insertNewNode(yylineno, "LEFT_BRACKET", yytext); return LEFT_BRACKET; }
{RIGHT_BRACKET}     { insertNewNode(yylineno, "RIGHT_BRACKET", yytext); return RIGHT_BRACKET; }

{SEMICOLON}   { insertNewNode(yylineno, "SEMICOLON", yytext); return SEMICOLON; }
{COMMA}       { insertNewNode(yylineno, "COMMA", yytext); return COMMA; }
{DCOLON}      { insertNewNode(yylineno, "DCOLON", yytext); return DCOLON; }
{COLON}       { insertNewNode(yylineno, "COLON", yytext); return COLON; }
{DOTS}        { insertNewNode(yylineno, "DOTS", yytext); return DOTS; }
{DOT}         { insertNewNode(yylineno, "DOT", yytext); return DOT; }

{COMMENT}         { insertNewNode(yylineno, "COMMENT", yytext); return COMMENT; }
{MULTICOMMENT}    { insertNewNode(yylineno, "MULTICOMMENT", yytext); return MULTICOMMENT; }

{NEW_LINE}    { line++; /* Συνήθως δεν επιστρέφεται token για new line */ }

{ID}         { insertNewNode(yylineno, "ID", yytext); 
                yylval.strVal =strdup(yytext);
                return ID; 
            }


%%

/*int main(int argc,char** argv) {
	if (argc > 1) {
		if (!(yyin = fopen(argv[1], "r"))) {

			fprintf(stderr, "cannot read file: %s\n", argv[1]);
			return 1;
		}
	} 
	if(argc > 2){
	   if (!(yyout = fopen(argv[2], "w"))) {

			fprintf(stderr, "cannot write file: %s\n", argv[2]);
			return 1;
		}
	}
	yylex();
	printList();
	return 0;
}*/






