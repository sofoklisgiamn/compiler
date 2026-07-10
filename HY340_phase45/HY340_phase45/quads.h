#include "SymbolTable.h"
#ifndef QUADS_H
#define QUADS_H
#define EXPAND_SIZE 1024
#define CURR_SIZE (total*sizeof(struct quad))
#define NEW_SIZE (EXPAND_SIZE*sizeof(struct quad)+CURR_SIZE)


enum expr_t{
    var_e,
    tableitem_e,

    programfunc_e,
    libraryfunc_e,

    arithexpr_e,
    boolexpr_e,
    assignexpr_e,
    newtable_e,

    constint_e,
    constdouble_e,
    constbool_e,
    const_string_e,

    nil_e,
};


struct expr{
    enum expr_t  type;
    SymbolTableElement * sym;
    struct expr * index;
    int intConst;
    double doubleConst;
    char * strConst;
    unsigned char boolConst;
    struct expr * next;
    unsigned int  offset;
	unsigned quadstart;      
    unsigned* truelist;      
    unsigned* falselist;
};


enum iopcode {
    assign,
    add,
    sub,
    mul,
    div_,
    mod,
    uminus,
    and_,
    or_,
    not_,
    if_eq,
    if_noteq,
    if_lesseq,
    if_geatereq,
    if_less,
    if_greater,
	jump_,
    call,
    param,
    ret,
    getretval,
    funcstart,
    funcend,
    tablecreate,
    tablegetelem,
    tablesetelem
};

struct quad{
    enum iopcode op;
    struct expr* result;
    struct expr* arg1;
    struct expr* arg2;
    unsigned label;
    unsigned line;
    unsigned int taddress;

};

struct breakstruct{
    unsigned int quadofbreak;
    int loopcounter;
    
};
struct continuestruct{
    unsigned int quadofcontinue;
    int loopcounter;
    
};






char *functionNames[100]={""};
int functionIndex=-1;
unsigned int tcounter = 0;
unsigned int FunctionOffsets[100];
unsigned int offset=0;
unsigned int Formaloffset=0;
int currQuad = 0;
unsigned total = 0;
struct quad * quad_array;
unsigned int isMember=0;
unsigned int isArray=0;
unsigned int normCall=0;
struct expr * tmpExprCall;

int loopcounter = -1;
int breakscounter = -1;
int continuescounter = -1;
struct breakstruct *breaks[100];
struct continuestruct* continues[100];


struct expr * lvalue_newexpr(SymbolTableElement * sym){
    struct expr * newExpr= (struct expr *)malloc(sizeof(struct expr));
    if(sym==NULL){
        return ;
    }
    newExpr->sym=sym;
    
    newExpr->strConst=strdup(sym->name);
    
    if(sym->type== USERFUNC)
	    newExpr->type=programfunc_e;
	else if(sym->type== LIBFUNC)
	    newExpr->type=libraryfunc_e;
	else
	    newExpr->type=var_e;



    newExpr->index=NULL;
    newExpr->next=NULL;

    return newExpr;


}    



void int_to_str(int num, char *str) {
    int i = 0, is_negative = 0;

    if (num == 0) {
        str[i++] = '0';
        str[i] = '\0';
        return;
    }

    if (num < 0) {
        is_negative = 1;
        num = -num;
    }

    while (num > 0) {
        str[i++] = (num % 10) + '0';
        num /= 10;
    }

    if (is_negative) str[i++] = '-';

    str[i] = '\0';

    // Αντιστροφή
    for (int j = 0; j < i / 2; ++j) {
        char temp = str[j];
        str[j] = str[i - j - 1];
        str[i - j - 1] = temp;
    }
}


struct expr* ConstInt_exp(int Num){
	struct expr* newexpr = (struct expr*)malloc (sizeof(struct expr) );
	newexpr->type = constint_e;
	newexpr->intConst = Num;
	return newexpr;
}

struct expr* ConstDouble_exp(double Num){
	struct expr* newexpr = (struct expr*)malloc (sizeof(struct expr) );
	newexpr->type = constdouble_e;
	newexpr->doubleConst = Num;
	
	return newexpr;
}




struct expr* ConstString_exp(char *str){
	struct expr* newexpr = (struct expr*)malloc (sizeof(struct expr) );
	newexpr->type = const_string_e;
	newexpr->strConst = strdup(str);
	
	return newexpr;
}

struct expr* ConstBool_exp(int Bool){
	struct expr* newexpr = (struct expr*)malloc (sizeof(struct expr) );
	newexpr->type = constbool_e;
	newexpr->boolConst = Bool;
	
	return newexpr;
}
struct expr* ConstNil_exp()
{
	struct expr *newexpr = (struct expr*)malloc (sizeof(struct expr));
	newexpr->type = nil_e;
  
	return newexpr;
}

char* newtempname() {
    char tmp[20], numstr[20];
    strcpy(tmp, "_t");
    int_to_str(tcounter++, numstr);
    strcat(tmp, numstr);
    return strdup(tmp); // επιστρέφει αντιγραμμένο string (δεν χάνεται μετά τη συνάρτηση)
}

char* currenttempname() {
    char tmp[20], numstr[20];
    strcpy(tmp, "_t");
    int_to_str(tcounter-1, numstr);  // όχι tcounter++ εδώ
    strcat(tmp, numstr);
    return strdup(tmp); // επιστρέφει string που μπορεί να χρησιμοποιηθεί άφοβα
}

struct expr* newexpr(enum expr_t t)
{
	struct expr* e=(struct expr*)malloc(sizeof(struct expr));
	memset(e,0,sizeof(struct expr));
	e->type =t;
	
	return e;
}

struct quad *insertQuad(enum iopcode op, struct expr *Result,struct expr *Arg1,struct expr *Arg2, unsigned int label, unsigned int line)
{
	if(currQuad==total)
	      expand();

	struct quad *newquad=quad_array+currQuad++;
	newquad->op=op;
	newquad->result=Result;
	newquad->arg1=Arg1;
	newquad->arg2=Arg2;
	newquad->line=currQuad;
	newquad->label=label;

	return newquad;
}

/*Inserts a quad with a hidden variable as a result*/
struct expr *insertExpr(enum iopcode op, struct expr *Arg1,struct expr *Arg2, unsigned int line,enum expr_t type)
{
	struct expr *result = NULL;
	result=(struct expr *)malloc(sizeof(struct expr));
	char *name = newtempname();

	result=newexpr(type);
	result->strConst=strdup(name);
   	
	insertQuad(op,result,Arg1,Arg2,-1,line);

	return result;
}

void backpatch(unsigned int* list, unsigned int label) {
    if (!list) return;
    for (unsigned int i = 0; i < list[0]; ++i)
        jumpcorrection(list[i + 1], label);
    free(list);
}

void jumpcorrection(int quadNo, unsigned int label) {
    quad_array[quadNo].label = label;
}

unsigned int* newlist(unsigned int quad) {
    unsigned int* list = (unsigned int*) malloc(sizeof(unsigned int) * 2);
    list[0] = 1;        
    list[1] = quad;     
    return list;
}

void convertToBoolIfNeeded(struct expr* e,unsigned int yylineno) {
    if (!e) return;

    if (e->type != boolexpr_e) {

        insertQuad(if_eq, e, ConstBool_exp(1), NULL, 0, yylineno);




        e->type = boolexpr_e;
    }
}

  SymbolTableElement* newtemp(const char* name, SymbolTable* Table, unsigned int scope, unsigned int line) {
    // Ψάχνουμε αν υπάρχει ήδη με αυτό το όνομα στο τρέχον scope
    SymbolTableElement* temp = convertIDtoSymbolTableElement((char*)name, scope, line, LOKAL, VARIABLE, 1);
    
    if (LookUpForElement(temp, Table) == 1) {
        free(temp->name);
        free(temp);
        // Αν υπάρχει ήδη, επιστρέφουμε pointer προς το υπάρχον στοιχείο
        for (int i = 0; i < Table->size; i++) {
            if (!strcmp(Table->entries[i].name, name) &&
                Table->entries[i].scope == scope &&
                Table->entries[i].isActive) {
                return &Table->entries[i];
            }
        }
        return NULL; // Δεν βρέθηκε ενεργό αλλά υπήρχε (ασυνήθιστο)
    } else {
        // Δεν υπάρχει, άρα το εισάγουμε
        insertElement(temp, Table);
        return &Table->entries[Table->size - 1]; // Επιστροφή του τελευταίου
    }
}

  struct expr *emit_iftableitem(struct expr *e,int line,SymbolTable * Table,int scope,int yylineno){
   struct expr *result;

   if(e->type != tableitem_e){

      return(e);
   }
   else{
      char *name=newtempname();
      result = newexpr(e->type);
      result->sym = newtemp(name,Table,scope,yylineno);
      result->strConst=strdup(name);
      
      insertQuad(tablegetelem,result,e,e->index,-1,line);
      return(result);
   }

   return NULL;
}



struct expr *table_emit(struct expr *arg1,struct expr *arg2,int line,SymbolTable *Table,int scope,int yylineno){
      struct expr *new1 = NULL;
      struct expr *tmp = NULL;
      
     tmp = emit_iftableitem(arg1,line,Table,scope,yylineno);

      new1 = newexpr(tableitem_e);
      new1->sym = tmp->sym;
      new1->strConst=strdup(tmp->sym->name);
      new1->index = arg2;
      return new1;
}


void expand(){
	struct quad *newquads=( struct quad*)malloc(NEW_SIZE);

	memcpy(newquads,quad_array,CURR_SIZE);
	free(quad_array);

	quad_array= newquads;
	total=total+EXPAND_SIZE;
}


struct expr *insert_tableelist(struct expr* elist,int line,SymbolTable * Table)
{
	struct expr* t=(struct expr*)malloc(sizeof(struct expr));
	t->type =newtable_e;
	struct expr* tmp;
	int j=0;
	char* tmpname=strdup(newtempname());
	insertElement(convertIDtoSymbolTableElement(tmpname,scope,line,LOKAL,VARIABLE,1),Table);
	t->sym=convertIDtoSymbolTableElement(tmpname,scope,line,LOKAL,VARIABLE,1);
	

	t->strConst=tmpname;
	insertQuad(tablecreate,t,NULL,NULL,-1,line);
   	tmp = elist;
   	while(tmp!=NULL){
      	insertQuad(tablesetelem,t,ConstInt_exp(j),tmp,-1,line);
      	tmp=tmp->next;
      	j++;
   	}
   	return t;
}


struct expr* reverse_list(struct expr *head)
{
  struct expr *temp;
  if(head==NULL)
    return NULL;
  if (head->next == NULL) 
    temp = head;
  else {
    temp = reverse_list(head->next);
    head->next->next = head;
    head->next = NULL;
  }
}



void PrintQuads() {
    printf("%-5s %-20s %-20s %-20s %-20s %-5s\n", "ID", "OPCODE", "RESULT", "ARG1", "ARG2", "LABEL");
    printf("--------------------------------------------------------------------------------------------\n");

    int j = 0;
    struct quad *tmp = quad_array;

    while (j < currQuad) {
        printf("%-5d", j);
        tmp = quad_array + j++;

        switch (tmp->op) {
            case assign:        printf("%-20s", "ASSIGN"); break;
            case add:           printf("%-20s", "ADD"); break;
            case sub:           printf("%-20s", "SUB"); break;
            case mul:           printf("%-20s", "MUL"); break;
            case div_:          printf("%-20s", "DIV"); break;
            case mod:           printf("%-20s", "MOD"); break;
            case and_:          printf("%-20s", "AND"); break;
            case or_:           printf("%-20s", "OR"); break;
            case not_:          printf("%-20s", "NOT"); break;
            case if_eq:         printf("%-20s", "IF_EQ"); break;
            case if_noteq:      printf("%-20s", "IF_NOTEQ"); break;
            case if_greater:    printf("%-20s", "IF_GREATER"); break;
            case if_lesseq:     printf("%-20s", "IF_LESSEQ"); break;
            case if_geatereq:   printf("%-20s", "IF_GREATEREQ"); break;
            case if_less:       printf("%-20s", "IF_LESS"); break;
            case jump_:         printf("%-20s", "JUMP"); break;
            case call:          printf("%-20s", "CALL"); break;
            case getretval:     printf("%-20s", "GETRETVAL"); break;
            case funcstart:     printf("%-20s", "FUNCSTART"); break;
            case funcend:       printf("%-20s", "FUNCEND"); break;
            case tablecreate:   printf("%-20s", "TABLECREATE"); break;
            case tablegetelem:  printf("%-20s", "TABLEGETELEM"); break;
            case tablesetelem:  printf("%-20s", "TABLESETELEM"); break;
            case ret:           printf("%-20s", "RETURN"); break;
            case uminus:        printf("%-20s", "UMINUS"); break;
            case param:         printf("%-20s", "PARAM"); break;
            default:            printf("%-20s", "***"); break;
        }

        printExprInline(tmp->result);
        printExprInline(tmp->arg1);
        printExprInline(tmp->arg2);

        if (tmp->label != -1)
            printf("%-5d", tmp->label);
        else
            printf("%-5s", "-");

        printf("\n");
    }
}


const char* exprTypeToString(enum expr_t type) {
    switch (type) {
        case var_e: return "var_e";
        case tableitem_e: return "tableitem_e";
        case programfunc_e: return "programfunc_e";
        case libraryfunc_e: return "libraryfunc_e";
        case arithexpr_e: return "arithexpr_e";
        case boolexpr_e: return "boolexpr_e";
        case assignexpr_e: return "assignexpr_e";
        case newtable_e: return "newtable_e";
        case constint_e: return "constint_e";
        case constdouble_e: return "constdouble_e";
        case constbool_e: return "constbool_e";
        case const_string_e: return "const_string_e";
        case nil_e: return "nil_e";
        default: return "UNKNOWN";
    }
}


void printExpr(struct expr *e){
	switch(e->type){
	  case var_e:
		printf("%s\t", e->strConst);
		break;
	  case tableitem_e:
		printf("%s\t", e->strConst);
		break;
	  case programfunc_e:
		printf("%s\t", e->strConst);
		break;
	  case libraryfunc_e:
		printf("%s\t", e->strConst);
		break;
	  case arithexpr_e:
		printf("%s\t", e->strConst);
		break;
	  case boolexpr_e:
		printf("%s\t", e->strConst);
		break;
	  case assignexpr_e:
		printf("%s\t", e->strConst);
		break;
	  case newtable_e:
		printf("%s\t", e->strConst);
		break;
	  case constint_e:
		printf("%d\t",e->intConst);
		break;
    case constdouble_e:
		printf("%d\t",e->doubleConst);
		break;
	  case constbool_e:
		if(e->boolConst)
		      printf("TRUE\t");
		else
		      printf("FALSE\t");
		break;
	  case const_string_e:
		printf("\"%s\"",e->strConst);
		break;
	  case nil_e:
		printf("null\t");
		break;
	  default:
		printf("***\t");
	}
}

void printExprInline(struct expr* e) {
    if (!e) {
        printf("%-20s", "-");
        return;
    }

    char buffer[256];
    // Εκτροπή stdout προσωρινά για να χρησιμοποιήσεις printExpr χωρίς αλλαγές;
    // Ή απλώς "χειροκίνητα" αντιγραφή
    switch(e->type){
        case constint_e:
            snprintf(buffer, sizeof(buffer), "%d", e->intConst);
            break;
        case constdouble_e:
            snprintf(buffer, sizeof(buffer), "%.2f", e->doubleConst);
            break;
        case constbool_e:
            snprintf(buffer, sizeof(buffer), "%s", e->boolConst ? "TRUE" : "FALSE");
            break;
        case nil_e:
            snprintf(buffer, sizeof(buffer), "null");
            break;
		case const_string_e:
		  snprintf(buffer, sizeof(buffer),"\"%s\"", e->strConst);
		  break;
        default:
            snprintf(buffer, sizeof(buffer), "%s", e->strConst ? e->strConst : "-");
    }

    printf("%-20s", buffer);
}


void debug_expr_list(struct expr* e) {
    int i = 0;
    while (e) {
        printf("  → arg[%d]: type=%d", i, e->type);
        if (e->type == const_string_e && e->strConst)
            printf(" | value=\"%s\"", e->strConst);
        else if (e->type == constint_e)
            printf(" | value=%lf", e->intConst);
        else if (e->type == var_e && e->sym)
            printf(" | var=%s", e->sym->name);
        printf("\n");
        e = e->next;
        i++;
    }
}
#endif