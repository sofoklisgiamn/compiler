%{


#include "SymbolTable.h"
#include "avm1.h"

extern FILE * yyout;
extern FILE * yyin;
extern char * yytext;
extern char * yyval;
extern int yylineno;
extern  unsigned int scope;
extern struct expr * tempExpr;

SymbolTable * Table;
int yylex(void);
int yyerror(const char *s);
Stack * Stack_S;




%}

%start program

%token BREAK
%token CONTINUE
%token	FOR
%token RETURN
%token IF
%token WHILE
%token ELSE
%token FUNCTION
%token	LOCAL
%token	TRUE
%token	FALSE
%token 	NIL
%token	NOT
%token	AND 
%token	OR


%token EQUAL	  	
%token NEQUAL		

%token PPLUS		
%token MMINUS		
%token UMINUS	


%token PLUS	   	
%token ASSIGN		
%token MINUS	  	
%token MULTI	  	
%token DIV		    
%token MOD	   



%token GREATER	
%token LESS		


%token GREATER_EQUAL
%token LESS_EQUAL	  


%token ID

%token INTCONST
%token REALNUM		
%token NUMBER
%token STRING		

%token LEFT_PARENTHESES	
%token RIGHT_PARENTHESES	

%token LEFT_BRACKET	
%token RIGHT_BRACKET	

%token LEFT_BRACE	
%token RIGHT_BRACE


%token SEMICOLON
%token COMMA		
%token DCOLON		
%token COLON		
%token DOTS		
%token DOT		




%token COMMENT		
%token MULTICOMMENT	


%nonassoc IF
%nonassoc ELSE


%union
{
	char* strVal;
	int intVal;
	double dbVal;
	struct expr *expression;
	struct stmt *statement;
	struct quad *quad;
}

%type <expression>      assignexpr
%type <expression>      expr
%type <expression>      term
%type <expression>      primary
%type <expression>      objectdef
%type <expression>      funcdef
%type <expression>      const
%type <expression>      lvalue
%type <expression>      member
%type <expression>      call
%type <expression>      callsuffix
%type <expression>      normcall
%type <expression>      methodcall
%type <expression>      elist
%type <expression>      cexprs
%type <expression>      indexed
%type <expression>      clindexedelem
%type <expression>      indexedelem
%type <expression>		block
%type <expression>		ifstmt
%type <expression>		whilestmt
%type <expression>		forstmt
%type <expression>		returnstmt
%type <expression> 		stmt
%type <expression>  	statements
%type <intVal>       ifstart
%type <intVal>       M
%type <intVal>       N
%type <intVal>       Wn
%type <intVal>       W0
%type <intVal>       W1
%type <intVal>       F0
%type <intVal>       F1
%type <intVal>       F2
%type <intVal>       F3
%type <intVal>       Fn



%right	ASSIGN

%left	AND OR

%nonassoc	EQUAL NEQUAL

%nonassoc	GREATER GREATER_EQUAL LESS LESS_EQUAL

%left	PLUS MINUS

%left	MULTI DIV MOD

%right	NOT PPLUS MMINUS UMINUS

%left	DOT DOTS

%left	LEFT_BRACKET RIGHT_BRACKET

%left	LEFT_PARENTHESES RIGHT_PARENTHESES





%%

program
  : statements 
  ;

statements
  : stmt statements  
  | /* empty */ 
  ;

stmt
  : expr SEMICOLON {isMember=0;}
  | ifstmt 
  | whilestmt 
  | forstmt 
  | returnstmt
  | BREAK SEMICOLON{
      if(loopcounter < 0){
        printf("no loop for break in line %d", yylineno);

      }
      else{
        breakscounter++;
        breaks[breakscounter]->loopcounter = loopcounter;
        breaks[breakscounter]->quadofbreak = currQuad;
        insertQuad(jump_,NULL,NULL,NULL, -1,yylineno);
      }

    
  }

  | CONTINUE SEMICOLON{
      if(loopcounter < 0){
        printf("no loop for continue in line %d", yylineno);

      }
      else{
        continuescounter++;
        continues[continuescounter]->loopcounter = loopcounter;
        continues[continuescounter]->quadofcontinue = currQuad;
        insertQuad(jump_,NULL,NULL,NULL, -1,yylineno);
      }
  }
  | block
  | funcdef 
  | SEMICOLON 
  ;

expr
  : assignexpr {$$=$1;}
  | expr PLUS expr{ $$=insertExpr(add,$1,$3, currQuad,arithexpr_e);
                    if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
fprintf(yyout,"expr ==>  expr + expr  \n");}
  | expr MINUS expr { $$=insertExpr(sub,$1,$3, currQuad,arithexpr_e);
                    if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
fprintf(yyout,"expr ==>  expr + expr  \n");}
  | expr MULTI expr { $$=insertExpr(mul,$1,$3, currQuad,arithexpr_e);
   if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
                  
fprintf(yyout,"expr ==>  expr + expr  \n");}
  | expr DIV expr { $$=insertExpr(div_,$1,$3, currQuad,arithexpr_e);
   if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
fprintf(yyout,"expr ==>  expr + expr  \n");}
  | expr MOD expr { $$=insertExpr(mod,$1,$3, currQuad,arithexpr_e);
    if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
fprintf(yyout,"expr ==>  expr + expr  \n");}

 | expr EQUAL expr {
 insertQuad(if_eq,NULL, $1, $3,currQuad+3,currQuad);
 $$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);
if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
 insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
 insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);
 fprintf(yyout,"expr ==>  expr == expr  \n");  
}
| expr NEQUAL expr { insertQuad(if_noteq,NULL, $1, $3,currQuad+3,currQuad);
 $$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);
if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
 insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
 insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);
 
 
 fprintf(yyout,"expr ==>  expr != expr  \n");
}
| expr GREATER expr { insertQuad(if_greater,NULL, $1, $3,currQuad+3,currQuad);
 $$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);
if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
 insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
 insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);
 
 
 fprintf(yyout,"expr ==>  expr > expr  \n");
}
| expr LESS expr { insertQuad(if_less,NULL, $1, $3,currQuad+3,currQuad);
 $$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);
  if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
 insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
 insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);
 
 
 fprintf(yyout,"expr ==>  expr < expr \n");
}
| expr GREATER_EQUAL expr {   insertQuad(if_geatereq,NULL, $1, $3,currQuad+3,currQuad);
$$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);
if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);


fprintf(yyout,"expr ==> expr >= expr  \n");
}
| expr LESS_EQUAL expr {   insertQuad(if_lesseq,NULL, $1, $3,currQuad+3,currQuad);
$$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);
if(scope==0){
                        insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    }else{
                    insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Programm Variable");
                    }
                     offset++;
insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);


fprintf(yyout,"expr ==> expr <= expr  \n");
}
  | expr AND expr { 
							$$=insertExpr(if_eq,$1, $3, currQuad,boolexpr_e);
              	quad_array[currQuad-1].result=NULL;
                	quad_array[currQuad-1].label=currQuad+2;
                insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    offset++;
							 // insertQuad(if_eq,NULL, $$, ConstBool_exp(1),currQuad+3,currQuad);
							  $$=insertExpr(assign,ConstBool_exp(0),NULL, currQuad,boolexpr_e);	
                  insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    offset++;
							  insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
							  insertQuad(assign,$$, ConstBool_exp(1), NULL,-1, boolexpr_e);

fprintf(yyout,"expr ==>  expr + expr  \n");}
  | expr OR  expr {  	$$=insertExpr(if_eq,$1, ConstBool_exp(1), currQuad,boolexpr_e);
              	quad_array[currQuad-1].result=NULL;
                	quad_array[currQuad-1].label=currQuad+3;
                  insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    offset++;
                  insertQuad(jump_,NULL,NULL,NULL,currQuad+1,currQuad);
							  insertQuad(if_eq,NULL, $3, ConstBool_exp(1),currQuad+2,currQuad);
               insertQuad(jump_,NULL,NULL,NULL,currQuad+3,currQuad);
							  $$=insertExpr(assign,ConstBool_exp(1),NULL, currQuad,boolexpr_e);
              
                  insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    offset++;	
							  insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
							  insertQuad(assign,$$, ConstBool_exp(0), NULL,-1, boolexpr_e);
  
fprintf(yyout,"expr ==>  expr + expr  \n");}
  | term{ $$ = $1;
 fprintf(yyout,"expr ==> term  \n");}


term
  : LEFT_PARENTHESES expr RIGHT_PARENTHESES
  | UMINUS expr 
  | NOT expr {$$=insertExpr(if_eq,$2, ConstBool_exp(1), currQuad,boolexpr_e);
                  quad_array[currQuad-1].result=NULL;
                	quad_array[currQuad-1].label=currQuad+3;
                   insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    offset++;
                     insertQuad(jump_,NULL,NULL,NULL,currQuad+1,currQuad);
                    insertQuad(assign,$$,ConstBool_exp(1),NULL, currQuad,boolexpr_e);
                     insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
                    $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
                    offset++;	
                    insertQuad(jump_,NULL,NULL,NULL,currQuad+2,currQuad);
                    insertQuad(assign,$$, ConstBool_exp(0), NULL,-1, boolexpr_e);
					  }
  | PPLUS lvalue{
 
  $$=$2; 

    int flag=1;
      for(int i=scope; i>-1; i--){

        if(LookUpForElementV2(convertIDtoSymbolTableElement(yylval.strVal,i,yylineno,USERFUNC,FUNKTION,1),Table)==1
        || checkIfShadows(yylval.strVal,Table)){
          printf("Error in line %d, can't ++  a function\n",yylineno);
          flag=0;
          break;
        }
      }

      if(flag){
       SymbolTableElement * newElement=convertIDtoSymbolTableElement(yylval.strVal,scope,yylineno,0,VARIABLE,1);
      int i;
      int Notfound=1;
      if(!checkIfShadows(yylval.strVal,Table)){
        for(i=scope;i>-1;i--){
        newElement->scope=i;
        if(LookUpForElement(newElement,Table)==1){
          Notfound=0;
          $$=insertExpr(add,$2,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $2,$$ ,NULL , -1, yylineno);
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
           offset++;

          if(i!=0){
            if(FuncSearch(scope-1,Table)){
              printf("Error!!! In Line %d | Can not access %s\n",yylineno, yylval.strVal);
            }
            break;
          }
        }else if(LookUpForElement(newElement,Table)==2){
          Notfound=0;
          printf("Error in line %d, diffrent entry type, the one is function and the other variable '%s'",yylineno,newElement->name);
        }
      }
      if(Notfound){
        if(scope ==0){
          newElement->type=GLOBAL;
          newElement->scope=scope;
          newElement->offset=offset++;
          newElement->Space=strdup("Programm Variable");
          insertElementWithOffset(newElement,Table);
          $$=insertExpr(add,$2,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $2,$$,NULL , -1, yylineno);
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
          offset++;
        }else{
          newElement->type=LOKAL;
          newElement->scope=scope;
          if(functionIndex>=0){
            newElement->offset=FunctionOffsets[functionIndex]++;
            newElement->Space=strdup("Function Local");
          }else{
            newElement->offset=offset++;
            newElement->Space=strdup("Programm Variable");
          }
          insertElement(newElement,Table);
          $$=insertExpr(add,$2,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $2,$$ ,NULL, -1, yylineno);
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
           offset++;

        }
      }
      }
    }
  } 
  | lvalue{/*
    struct expr* tempexpr;
    int flag=1;
      for(int i=scope; i>-1; i--){

        if(LookUpForElementV2(convertIDtoSymbolTableElement(yylval.strVal,i,yylineno,USERFUNC,FUNKTION,1),Table)==1
        || checkIfShadows(yylval.strVal,Table)){
          printf("Error in line %d, can't ++  a function\n",yylineno);
          flag=0;
          break;
        }
      }

      if(flag){
       SymbolTableElement * newElement=convertIDtoSymbolTableElement(yylval.strVal,scope,yylineno,0,VARIABLE,1);
      int i;
      int Notfound=1;
      if(!checkIfShadows(yylval.strVal,Table)){
        for(i=scope;i>-1;i--){
        newElement->scope=i;
        if(LookUpForElement(newElement,Table)==1){
          Notfound=0;
           tempexpr=insertExpr(add,$1,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $1,tempexpr , NULL, -1, yylineno);
            insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
           offset++;
          if(i!=0){
            if(FuncSearch(scope-1,Table)){
              printf("Error!!! In Line %d | Can not access %s\n",yylineno, yylval.strVal);
            }
           
            break;
          }
        }else if(LookUpForElement(newElement,Table)==2){
          Notfound=0;
          printf("Error in line %d, diffrent entry type, the one is function and the other variable '%s'",yylineno,newElement->name);
        }
      }
      if(Notfound){
        if(scope ==0){
          newElement->type=GLOBAL;
          newElement->scope=scope;
          newElement->offset=offset++;
          newElement->Space=strdup("Programm Variable");
          insertElementWithOffset(newElement,Table);
          tempexpr=insertExpr(add,$1,ConstInt_exp(1), currQuad,arithexpr_e);
           insertQuad(assign, $1,tempexpr , NULL, -1, yylineno);
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
           offset++;


        }else{
          newElement->type=LOKAL;
          newElement->scope=scope;
          if(functionIndex>=0){
            newElement->offset=FunctionOffsets[functionIndex]++;
            newElement->Space=strdup("Function Local");
          }else{
            newElement->offset=offset++;
            newElement->Space=strdup("Programm Variable");
          }
          insertElement(newElement,Table);
           tempexpr=insertExpr(add,$1,ConstInt_exp(1), currQuad,arithexpr_e);
           insertQuad(assign, $1,tempexpr , NULL, -1, yylineno);
            insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
           offset++;

        }
      }
      }
    }*/
  
    struct expr* tempexpr;
    tempexpr=insertExpr(add,$1,ConstInt_exp(1), currQuad,arithexpr_e);
    insertQuad(assign, $1,tempexpr , NULL, -1, yylineno);

     insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
      tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");

  } PPLUS 
  | MMINUS lvalue {
    $$=$2;
    int flag=1;
      for(int i=scope; i>-1; i--){

        if(LookUpForElementV2(convertIDtoSymbolTableElement(yylval.strVal,i,yylineno,USERFUNC,FUNKTION,1),Table)==1
        || checkIfShadows(yylval.strVal,Table)){
          printf("Error in line %d, can't --  a function\n",yylineno);
          flag=0;
          break;
        }
      }

      if(flag){
       SymbolTableElement * newElement=convertIDtoSymbolTableElement(yylval.strVal,scope,yylineno,0,VARIABLE,1);
      int i;
      int Notfound=1;
      if(!checkIfShadows(yylval.strVal,Table)){
        for(i=scope;i>-1;i--){
        newElement->scope=i;
        if(LookUpForElement(newElement,Table)==1){
          Notfound=0;
           $$=insertExpr(sub,$2,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $2,$$,NULL, -1, yylineno);
         
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
          offset++;

          if(i!=0){
            if(FuncSearch(scope-1,Table)){
              printf("Error!!! In Line %d | Can not access %s\n",yylineno, yylval.strVal);
            }
            break;
          }
        }else if(LookUpForElement(newElement,Table)==2){
          Notfound=0;
          printf("Error in line %d, diffrent entry type, the one is function and the other variable '%s'",yylineno,newElement->name);
        }
      }
      if(Notfound){
        if(scope ==0){
          newElement->type=GLOBAL;
          newElement->scope=scope;
          newElement->offset=offset++;
          newElement->Space=strdup("Programm Variable");
          insertElementWithOffset(newElement,Table);
          $$=insertExpr(add,$2,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $2,$$,NULL, -1, yylineno);
          
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
         offset++;

        }else{
          newElement->type=LOKAL;
          newElement->scope=scope;
          if(functionIndex>=0){
            newElement->offset=FunctionOffsets[functionIndex]++;
            newElement->Space=strdup("Function Local");
          }else{
            newElement->offset=offset++;
            newElement->Space=strdup("Programm Variable");
          }
          insertElement(newElement,Table);
          $$=insertExpr(add,$2,ConstInt_exp(1), currQuad,arithexpr_e);
           insertQuad(assign, $2,$$,NULL, -1, yylineno);
          
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          $$->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
          offset++;
        }
      }
      }
    }
  }
  | lvalue{
    struct expr * tempexpr;
    int flag=1;
      for(int i=scope; i>-1; i--){

        if(LookUpForElementV2(convertIDtoSymbolTableElement(yylval.strVal,i,yylineno,USERFUNC,FUNKTION,1),Table)==1
        || checkIfShadows(yylval.strVal,Table)){
          printf("Error in line %d, can't -- a function\n",yylineno);
          flag=0;
          break;
        }
      }

      if(flag){
       SymbolTableElement * newElement=convertIDtoSymbolTableElement(yylval.strVal,scope,yylineno,0,VARIABLE,1);
      int i;
      int Notfound=1;
      if(!checkIfShadows(yylval.strVal,Table)){
        for(i=scope;i>-1;i--){
        newElement->scope=i;
        if(LookUpForElement(newElement,Table)==1){
          Notfound=0;
          tempexpr=insertExpr(sub,$1,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $1, tempexpr,NULL, -1, yylineno);
          
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
          offset++;
          if(i!=0){
            if(FuncSearch(scope-1,Table)){
              printf("Error!!! In Line %d | Can not access %s\n",yylineno, yylval.strVal);
            }
            break;
          }
        }else if(LookUpForElement(newElement,Table)==2){
          Notfound=0;
          printf("Error in line %d, diffrent entry type, the one is function and the other variable '%s'",yylineno,newElement->name);
        }
      }
     if(Notfound){
        if(scope ==0){
          newElement->type=GLOBAL;
          newElement->scope=scope;
          newElement->offset=offset++;
          newElement->Space=strdup("Programm Variable");
          insertElementWithOffset(newElement,Table);
          tempexpr=insertExpr(add,$1,ConstInt_exp(1), currQuad,arithexpr_e);
         insertQuad(assign, $1, tempexpr,NULL, -1, yylineno);
          
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
           offset++;
        }else{
          newElement->type=LOKAL;
          newElement->scope=scope;
          if(functionIndex>=0){
            newElement->offset=FunctionOffsets[functionIndex]++;
            newElement->Space=strdup("Function Local");
          }else{
            newElement->offset=offset++;
            newElement->Space=strdup("Programm Variable");
          }
          insertElement(newElement,Table);
           tempexpr=insertExpr(add,$1,ConstInt_exp(1), currQuad,arithexpr_e);
          insertQuad(assign, $1, tempexpr,NULL, -1, yylineno);
         
          insertElement(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable"),Table);
          tempexpr->sym=convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Programm Variable");
          offset++;
        }
      }
      }
    }} MMINUS
  | primary
  ;

assignexpr
  : lvalue{
    isArray=0;
    /*
    int flag=1;
      for(int i=scope; i>-1; i--){

        if(LookUpForElementV2(convertIDtoSymbolTableElement(yylval.strVal,i,yylineno,USERFUNC,FUNKTION,1),Table)==1
        || checkIfShadows(yylval.strVal,Table)){
          printf("Error in line %d, can't assign a value in a function\n",yylineno);
          flag=0;
          break;
        }
      }

      if(flag){
       SymbolTableElement * newElement=convertIDtoSymbolTableElement(yylval.strVal,scope,yylineno,0,VARIABLE,1);
      int i;
      int Notfound=1;
      if(!checkIfShadows(yylval.strVal,Table)){
        for(i=scope;i>-1;i--){
        newElement->scope=i;
        if(LookUpForElement(newElement,Table)==1){
          Notfound=0;
          if(i!=0){
            if(FuncSearch(scope-1,Table)){
              printf("Error!!! In Line %d | Can not access %s\n",yylineno, yylval.strVal);
            }
            break;
          }
        }else if(LookUpForElement(newElement,Table)==2){
          Notfound=0;
          printf("Error in line %d, diffrent entry type, the one is function and the other variable '%s'",yylineno,newElement->name);
        }
      }
      if(Notfound){
        if(scope ==0){
          newElement->type=GLOBAL;
          newElement->scope=scope;
          insertElement(newElement,Table);
           $1 = lvalue_newexpr(convertIDtoSymbolTableElement(yytext, scope, yylineno, 0, VARIABLE, 1));
        }else{
          newElement->type=LOKAL;
          newElement->scope=scope;
          insertElement(newElement,Table);
           $1 = lvalue_newexpr(convertIDtoSymbolTableElement(yytext, scope, yylineno, 0, VARIABLE, 1));
        }
      }
      }
    }*/
  } 

  ASSIGN expr {
           $4 = emit_iftableitem($4, currQuad,Table,scope,yylineno); // Αν είναι t.a, βγάλε _t1 = t["a"]

						    if(($1->type)==tableitem_e)
							{	
								insertQuad(tablesetelem,$4,$1,$1->index,-1,currQuad);
								
							}
							else
							{
								      if(isMember)
								      {
											insertQuad(assign, $1,$4, NULL, -1, yylineno);
								      }
								      else{
								      
									insertQuad(assign, $1,$4 , NULL, -1, yylineno);
									
									}

									
  }}
  ;

primary
  : lvalue {$$=emit_iftableitem($1,currQuad,Table, scope, yylineno);}
  | call {$$=$1;}
  | objectdef {$$=$1;}
  | LEFT_PARENTHESES funcdef RIGHT_PARENTHESES {$$=$2;}
  | const {$$=$1;}
  ;

lvalue
  : ID { 
    
    SymbolTableElement * newElement=convertIDtoSymbolTableElement(yytext,scope,yylineno,0,VARIABLE,1);
    SymbolTableElement * tempElement=NULL;
     SymbolTableElement * FormaltempElement=NULL;
    int i;
    int Notfound=1;
    if(!checkIfShadows(yytext,Table)){
      for(i=scope;i>-1;i--){
        
      newElement->scope=i;
    
      if(LookUpForElement(newElement,Table)==1){
        Notfound=0;
        if(functionIndex>=0){
           tempElement=LookUpForElementV3(convertIDtoSymbolTableElement(yytext, i, yylineno, LOKAL, VARIABLE, 1), Table);
        }else{
        tempElement=LookUpForElementV3(convertIDtoSymbolTableElement(yytext, i, yylineno, 0, VARIABLE, 1), Table);
        }
        FormaltempElement=LookUpForElementV3(convertIDtoSymbolTableElement(yytext, i, yylineno, FORMAL, VARIABLE, 1), Table);
        if(tempElement!=NULL){
            $$ = lvalue_newexpr(tempElement);
        }else if(FormaltempElement!=NULL){
           $$ = lvalue_newexpr(FormaltempElement);
          
            
        }


        if(i!=0){
          if(FuncSearch(scope-1,Table)){
            printf("Error!!! In Line %d | Can not access %s\n",yylineno, yytext);
          }
         
          break;
        }
      }else if(LookUpForElement(newElement,Table)==2){
        Notfound=0;
        $$ = lvalue_newexpr(LookUpForElementV3(convertIDtoSymbolTableElement(yytext, scope, yylineno, USERFUNC, FUNKTION, 1), Table));
        printf("Error in line %d, diffrent entry type, the one is function and the other variable '%s'",yylineno,newElement->name);
      }
    }
    if(Notfound){
        if(scope ==0){
          newElement->type=GLOBAL;
          newElement->scope=scope;
          newElement->offset=offset++;
          newElement->Space=strdup("Programm Variable");
          insertElementWithOffset(newElement,Table);
           $$ = lvalue_newexpr(newElement);
        }else{
          newElement->type=LOKAL;
          newElement->scope=scope;
          if(functionIndex>=0){
            newElement->offset=FunctionOffsets[functionIndex]++;
            newElement->Space=strdup("Function Local");
          }else{
            newElement->offset=offset++;
            newElement->Space=strdup("Programm Variable");
          }
          insertElement(newElement,Table);
           $$ = lvalue_newexpr(newElement);
        }
      }
  
    }else{
       $$ = lvalue_newexpr(LibFuncSearchWithName(yytext,0,Table));
    }
    


  }
  | LOCAL ID { 
    SymbolTableElement * newElement=convertIDtoSymbolTableElement(yytext,scope,yylineno,LOKAL,VARIABLE,1);
    if(LookUpForElement(newElement,Table)){
      printf("Error,redecleration of id '%s' in line %d\n",newElement->name,yylineno);
    }else{
      insertElement(newElement,Table);
       $$ = lvalue_newexpr(LookUpForElementV3(convertIDtoSymbolTableElement(yytext,scope,yylineno,LOKAL,VARIABLE,1),Table));
    }
  }
  | DCOLON ID { 
    SymbolTableElement * newElement =convertIDtoSymbolTableElement(yytext,0,yylineno,GLOBAL,VARIABLE,1);
    if(LookUpForElement(newElement,Table)==1){
      printf("Global id found with name '%s'\n",yytext);
       $$ = lvalue_newexpr(LookUpForElementV3(convertIDtoSymbolTableElement(yytext,0,yylineno,GLOBAL,VARIABLE,1),Table));
    }else{
      printf("Error, No id was found with this name'%s' in line %d\n",yytext,yylineno);
    }
    
    }
  | member {$$=$1;}
  ;

member
  : lvalue DOT ID{
      isMember=1;				
      $$ = table_emit($1,ConstString_exp(yylval.strVal),currQuad,Table,scope,yylineno);}
  | lvalue LEFT_BRACKET expr RIGHT_BRACKET{
    isArray = 1;
							isMember=1;
							$$=table_emit($1,$3,currQuad,Table,scope,yylineno);

  }
  | call DOT ID{
    isMember=1;
							$$ = table_emit($$,ConstString_exp(yylval.strVal),currQuad,Table,scope,yylineno);

  }
  | call LEFT_BRACKET expr RIGHT_BRACKET{
     isArray = 1;
							      isMember = 1;
							      $$ = table_emit($$,$3,currQuad,Table,scope,yylineno); 

  }
  ;

call
  : call LEFT_PARENTHESES elist RIGHT_PARENTHESES {
     struct expr *parametr;
								  parametr=$3;
								  while(parametr!=NULL){
									insertQuad(param, NULL,parametr,NULL, -1, currQuad);
									parametr=parametr->next;
                  struct expr* tmpexpr;
                  if(scope==0){
                  insertElement(convertIDtoSymbolTableElementWithOffset(newtempname(),scope,yylineno,0,VARIABLE,1,offset,"Program Variable"),Table);
                  tmpexpr=lvalue_newexpr(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Program Variable"));
                  }else{
                     insertElement(convertIDtoSymbolTableElementWithOffset(newtempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Program Variable"),Table);
                  tmpexpr=lvalue_newexpr(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Program Variable"));
                  } 
                   offset++;
                   
								  insertQuad(call,$1,NULL,NULL,-1,currQuad);
								  insertQuad(getretval,tmpexpr,NULL,NULL,-1,currQuad);
								  $$=tmpexpr;

								  }
  }
  | lvalue callsuffix {
    if (normCall){
      
      insertQuad(call,$1,NULL,NULL,-1,currQuad);	
    }else{

      insertQuad(param, NULL, $1, NULL, -1, currQuad);
							insertQuad(call,tmpExprCall,NULL,NULL,-1,currQuad);


    }
                if(scope==0){
                  insertElement(convertIDtoSymbolTableElementWithOffset(newtempname(),scope,yylineno,0,VARIABLE,1,offset,"Program Variable"),Table);
                  tmpExprCall=lvalue_newexpr(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,0,VARIABLE,1,offset,"Program Variable"));
                  }else{
                     insertElement(convertIDtoSymbolTableElementWithOffset(newtempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Program Variable"),Table);
                  tmpExprCall=lvalue_newexpr(convertIDtoSymbolTableElementWithOffset(currenttempname(),scope,yylineno,LOKAL,VARIABLE,1,offset,"Program Variable"));
                  } 
                   offset++;
                  insertQuad(getretval,tmpExprCall,NULL,NULL,-1,currQuad);
                  $$=tmpExprCall;

  }
  | LEFT_PARENTHESES funcdef RIGHT_PARENTHESES LEFT_PARENTHESES elist RIGHT_PARENTHESES 
  ;

callsuffix
  : normcall 
  | methodcall 
  ;

normcall
  : LEFT_PARENTHESES elist RIGHT_PARENTHESES{
     struct expr *parametr;
							  parametr=$2;
							  while(parametr!=NULL){
                  debug_expr_list(parametr);
                  insertQuad(param, NULL,parametr,NULL, -1, currQuad);
                  parametr=parametr->next;
							  }
                normCall = 1;
							 

  }
  ;

methodcall
  : DOTS ID{ tmpExprCall=insertExpr(tablegetelem, NULL, ConstString_exp(yylval.strVal), currQuad, tableitem_e);} LEFT_PARENTHESES elist RIGHT_PARENTHESES{
   struct  expr *parametr;
										parametr=reverse_list($5);
										while(parametr!=NULL){
											insertQuad(param, NULL,parametr,NULL, -1, currQuad);
											parametr=parametr->next;
										}
										normCall = 0;

  }
  ;

elist
  : expr cexprs {
      $1 = emit_iftableitem($1, currQuad, Table, scope, yylineno);
      struct expr* head = $1;
      struct expr* prev = head;
      struct expr* curr = $2;
      while (curr) {
          struct expr* fixed = emit_iftableitem(curr, currQuad, Table, scope, yylineno);
        
          prev->next = fixed;
          prev = fixed;
          curr = curr->next;
      }

      $$ = head;
  }
  | /* empty */ {
      $$ = NULL;
  }
;
cexprs	:COMMA expr cexprs {
			      $$=$2;
			      $$->next=$3;
			      
			      }
		| /*empty*/	   {
				    $$=NULL;

				    }	
		;


objectdef
  : LEFT_BRACKET elist RIGHT_BRACKET{$$=insert_tableelist($2,currQuad,Table);
}
  | LEFT_BRACKET indexed RIGHT_BRACKET {$$ = $2;}
  ;

indexed
  : /* empty */ 
  | indexedelem_list 
  ;

indexedelem_list
  : indexedelem 
  | indexedelem_list COMMA indexedelem 
  ;

indexedelem
  : LEFT_BRACE expr COLON expr RIGHT_BRACE 
  ;

block
    : LEFT_BRACE{scope++;} opt_stmt_list RIGHT_BRACE{HideForBracket(Table);scope--;}
    ;

opt_stmt_list
    : stmt_list
    | /* empty */
    ;

stmt_list
  : stmt_list stmt 
  | /* empty */ 
  ;

funcdef
  : FUNCTION ID{
    struct expr * tmpFunctionExpr;
     SymbolTableElement * newElement=convertIDtoSymbolTableElement(yytext,scope,yylineno,USERFUNC,FUNKTION,1);
     if(LookUpForElement(newElement,Table)==1){
      printf("Error in line %d,Function with this name '%s' already exists\n",yylineno,yytext);
     }else if(LookUpForElement(newElement,Table)==2){
      printf("Error in line %d,cant use the name '%s' beacause a variable has it already\n",yylineno,yytext);
     }else{
      if(!checkIfShadows(yytext,Table)){
        insertElement(newElement,Table);
        functionIndex++;
        functionNames[functionIndex]=strdup(yytext);
        tmpFunctionExpr=lvalue_newexpr(FuncSearchWithName(functionNames[functionIndex],scope,Table));
       
      
        
        insertQuad(funcstart, tmpFunctionExpr, NULL, NULL, -1, currQuad);
       
      

      }else{
        printf("Error in line %d,trying to shadow a lib with name '%s'\n",yylineno,yytext);
      }
     }
      
  } LEFT_PARENTHESES{scope++;} idlist RIGHT_PARENTHESES{scope--;Formaloffset=0;} block {
    struct expr * tmpFunctionExpr;
    tmpFunctionExpr=lvalue_newexpr(FuncSearchWithName(functionNames[functionIndex],scope,Table));
   
    insertQuad(funcend, tmpFunctionExpr, NULL, NULL, -1, currQuad);
    
   
    setFuncVarCounter(functionNames[functionIndex],scope,FunctionOffsets[functionIndex],Table);
    FunctionOffsets[functionIndex]=0;
    functionIndex--;
  }
  | FUNCTION LEFT_PARENTHESES{scope++;} idlist RIGHT_PARENTHESES{scope--;} block 
  ;

const
  : REALNUM { $$=ConstDouble_exp(yylval.dbVal);
  printf("NUMBER=%f\n",yylval.dbVal);}
  | INTCONST{ $$=ConstInt_exp(yylval.intVal);
  printf("NUMBER=%d\n",yylval.intVal);}
  | STRING { printf("STRING=%s\n",yylval.strVal);
    $$= ConstString_exp(yylval.strVal);}
  | NIL { $$=ConstNil_exp();}
  | TRUE{ $$=ConstBool_exp(1);}
  | FALSE { $$=ConstBool_exp(0);}
  ;

idlist
  : /* empty */ 
  | id_list 
  ;

id_list
  : ID { 
  
    SymbolTableElement * newElement=convertIDtoSymbolTableElement(yytext,scope,yylineno,FORMAL,VARIABLE,1);
    if(LookUpForElement(newElement,Table)==1){
      printf("Error, formal redeclaration in line %d for argument '%s'",yylineno,yytext);
    }else if(checkIfShadows(newElement->name,Table)){
      printf("Error, shadows lib in line %d for argument '%s'",yylineno,yytext);
    }else{
      newElement->offset=Formaloffset;
      newElement->Space=strdup("Formal Argument");
      Formaloffset++;
      insertElementWithOffset(newElement,Table);
    }
  }
  | id_list COMMA ID { 
    
     SymbolTableElement * newElement=convertIDtoSymbolTableElement(yytext,scope,yylineno,FORMAL,VARIABLE,1);
    if(LookUpForElement(newElement,Table)==1){
      printf("Error, formal redeclaration in line %d for argument '%s'",yylineno,yytext);
    }else if(checkIfShadows(newElement->name,Table)){
      
      printf("Error, shadows lib in line %d for argument '%s'",yylineno,yytext);
    }else{
     
      newElement->offset=Formaloffset;
      newElement->Space=strdup("Formal Argument");
      Formaloffset++;
      insertElementWithOffset(newElement,Table);
    }
  }
  ;

 
M:
  {  
    $$ = currQuad - 1;
   
  }
;

N:
    {
       
        insertQuad(jump_,NULL, NULL, NULL, -1,currQuad);
        $$ = currQuad - 1;
    }
    ;




ifstmt:

  ifstart stmt  {
    jumpcorrection($1,currQuad);
  }
  |ifstart stmt  {
    insertQuad(jump_,NULL, NULL, NULL, -1,currQuad);
    jumpcorrection($1,currQuad);
    } ELSE  stmt ;

ifstart : IF LEFT_PARENTHESES expr RIGHT_PARENTHESES{
insertQuad(if_eq,NULL, quad_array[currQuad-1].result, ConstBool_exp(1),currQuad+2,currQuad);
              insertQuad(jump_,NULL,NULL,NULL,-1,currQuad);
              $$ = currQuad - 1;
              };







W0:{
    loopcounter++;
    $$ = currQuad;
   
}
Wn:{
   
    $$ = currQuad;
   
}
W1:
  {
      insertQuad(if_eq,NULL, quad_array[currQuad-1].result, ConstBool_exp(1),currQuad+2,currQuad);
      insertQuad(jump_,NULL,NULL,NULL,-1,currQuad);
      $$ = currQuad - 1;
  }
    ;


whilestmt
  : WHILE Wn LEFT_PARENTHESES expr RIGHT_PARENTHESES W0 W1 stmt{
    printf("Currquad = %d \n",$2);
    insertQuad(jump_, NULL, NULL, NULL, $2, yylineno);
    jumpcorrection($7,currQuad);


    for(int i = 0; i < 100; i++){
          if(breaks[i]->loopcounter == loopcounter){
            jumpcorrection(breaks[i]->quadofbreak,currQuad);
            breaks[i]->loopcounter = -1;
            breaks[i]->quadofbreak = -1;
            breakscounter--;
          }

          if(continues[i]->loopcounter == loopcounter){
            jumpcorrection(continues[i]->quadofcontinue,$2);
            continues[i]->loopcounter = -1;
            continues[i]->quadofcontinue = -1;
            continuescounter--;
          }


        }
     
     
      loopcounter--;
   
   
  }
  ;


F0:{
    loopcounter++;
    $$ = currQuad;
    }

F1:{
      insertQuad(if_eq,NULL, quad_array[currQuad-1].result, ConstBool_exp(1),currQuad+2,currQuad);
      insertQuad(jump_,NULL,NULL,NULL,-1,currQuad);
      $$ = currQuad - 1;

}
F3:{
  $$ = currQuad;
}
F2:{
  insertQuad(jump_,NULL,NULL,NULL,0,yylineno);
  $$ = currQuad-1;
}
Fn:{
  $$ = currQuad;
}
forstmt
  : FOR LEFT_PARENTHESES elist SEMICOLON Fn expr F0 F1 SEMICOLON elist F2 SEMICOLON RIGHT_PARENTHESES F3 {jumpcorrection($8-1,currQuad);}stmt {
     
     
     
      insertQuad(jump_, NULL, NULL, NULL, $8+1, yylineno);
      jumpcorrection($8,currQuad);
     
     
      jumpcorrection($11,$5);
     

      for(int i = 0; i < 100; i++){
          if(breaks[i]->loopcounter == loopcounter){
            jumpcorrection(breaks[i]->quadofbreak,currQuad);
            breaks[i]->loopcounter = -1;
            breaks[i]->quadofbreak = -1;
            breakscounter--;
          }

          if(continues[i]->loopcounter == loopcounter){
            jumpcorrection(continues[i]->quadofcontinue,$8+1);
            continues[i]->loopcounter = -1;
            continues[i]->quadofcontinue = -1;
            continuescounter--;
          }

        }
     
     
      loopcounter--;
     
   

  }
  ;

returnstmt
  : RETURN SEMICOLON {if(functionIndex<0){
    printf("Error!!! In Line %d | Return statement found. Not in Function.\n",yylineno);
  }
    insertQuad(ret,NULL,NULL,NULL,-1,currQuad);

  }
  | RETURN expr SEMICOLON {if(functionIndex<0){
    printf("Error!!! In Line %d | Return statement found. Not in Function.\n",yylineno);
  }
    insertQuad(ret,$2,NULL,NULL,-1,currQuad);}
  ;


  %%


int yyerror(const char *s) {
  fprintf(stderr, "Syntax error: %s in line %d\n",s,yylineno);
  return 0;
}

int main(int argc,char ** argv){
  scope=0;
  Table=initSymbolTable();
  Stack_S=createStack();
  insertElement(convertIDtoSymbolTableElement("print",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("input",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("objectmemberkeys",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("objecttotalmembers",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("objectcopy",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("totalarguments",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("argument",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("typeof",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("strtonum",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("sqrt",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("cos",0,0,LIBFUNC,FUNKTION,1),Table);
  insertElement(convertIDtoSymbolTableElement("sin",0,0,LIBFUNC,FUNKTION,1),Table);
  int i;
  for(i = 0; i < 100; i++){
    
    breaks[i] = (struct breakstruct*)malloc(sizeof(struct breakstruct));
    breaks[i]->loopcounter = -1;
    breaks[i]->quadofbreak = -1;

    continues[i] = (struct continuestruct*)malloc(sizeof(struct continuestruct));
    continues[i]->loopcounter = -1;
    continues[i]->quadofcontinue = -1;

    FunctionOffsets[i]=0;

  }
  yyparse();

   printSymbolTable(Table);
  PrintQuads();
  generate_all();
  
 

 
  print_instruction();
  avm_read_binary(Table);
}