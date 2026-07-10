#include "quads.h"




#define EXPAND_SIZE 1024
#define CURR_SIZE (totalInstruction*sizeof(instruction ))
#define NEW_SIZE (EXPAND_SIZE*sizeof(instruction)+CURR_SIZE)


typedef enum vmopcode {
    assign_v,      add_v,         sub_v,
    mul_v,         div_v,         mod_v,
    uminus_v,      and_v,         or_v,
    not_v,         jeq_v,         jne_v,
    jle_v,         jge_v,         jlt_v,
    jgt_v,  jump_v,       call_v,        pusharg_v,
    funcenter_v,   funcexit_v,    newtable_v,
    tablegetelem_v, tablesetelem_v, nop_v
}vmopcode;

typedef enum vmarg_t {
    label_a       = 0,
    global_a      = 1,
    formal_a      = 2,
    local_a       = 3,
    number_a      = 4,
    string_a      = 5,
    bool_a        = 6,
    nil_a         = 7,
    userfunc_a    = 8,
    libfunc_a     = 9,
    retval_a      = 10
}vmarg_t;


typedef struct vmarg {
    vmarg_t type;
    unsigned val;
    SymbolTableElement * sym;
}vmarg;

typedef struct instruction {
    vmopcode opcode;
    vmarg *result;
    vmarg *arg1;
    vmarg *arg2;
    unsigned srcLine;
}instruction;

typedef struct userfunc {
    unsigned address;
    unsigned localSize;
    char* id;
}userfunc;

typedef struct returnList
{
	unsigned int label; 
	struct returnList *next;
} returnList;

typedef struct funcStack
{
	SymbolTableElement *sym;
	returnList* returnHead;
	int StartJump;
	struct funcStack* next;

} funcStack;
funcStack *FunctionStack = NULL;

void generate_relational(vmopcode opcode,struct quad * quad);
void generate(enum vmopcode,struct quad *q);
void generate_ADD(struct quad* q);
void generate_SUB(struct quad* q);
void generate_MUL(struct quad* q);
void generate_DIV(struct quad* q);
void generate_MOD(struct quad* q);
void generate_NEWTABLE(struct quad* q);
void generate_TABLEGETELEM(struct quad* q);
void generate_TABLESETELEM(struct quad* q);
void generate_ASSIGN(struct quad* q);
void generate_NOP(struct quad* q);
void generate_JUMP(struct quad* q);
void generate_UMINUS(struct quad *q);
void generate_IF_EQ(struct quad* q);
void generate_IF_NOTEQ(struct quad* q);
void generate_IF_GREATER(struct quad* q);
void generate_IF_GREATEREQ(struct quad* q);
void generate_IF_LESS(struct quad* q);
void generate_IF_LESSEQ(struct quad* q);
void generate_AND(struct quad* q);
void generate_NOT(struct quad* q);
void generate_OR(struct quad* q);
void generate_PARAM(struct quad* q);
void generate_CALL(struct quad* q);
void generate_GETRETVAL(struct quad* q);
void generate_FUNCSTART(struct quad* q);
void generate_RETURN(struct quad* q);
void generate_FUNCEND(struct quad* q);

void add_incomplete_jump (unsigned instrNo, unsigned iaddress);
void patch_incomplete_jumps();


typedef void (*generator_func_t) (struct quad*);

generator_func_t generators_t[] = {

	generate_ASSIGN,
	generate_ADD,
	generate_SUB,
	generate_MUL,
	generate_DIV,
	generate_MOD,
	generate_UMINUS,
	generate_AND,
	generate_OR,
	generate_NOT,
	generate_IF_EQ,
	generate_IF_NOTEQ,
	generate_IF_LESSEQ,
	generate_IF_GREATEREQ,
	generate_IF_LESS,
	generate_IF_GREATER,
	generate_JUMP,
	generate_CALL,
	generate_PARAM,
	generate_RETURN,
	generate_GETRETVAL,
	generate_FUNCSTART,
	generate_FUNCEND,
	generate_NEWTABLE,
	generate_TABLEGETELEM,
	generate_TABLESETELEM,
	generate_NOP
};


// Πίνακες / σταθερές / counters
double*  numConsts;
unsigned totalNumConsts=0;

char**   stringConsts;
unsigned totalStringConsts=0;

char**   namedLibfuncs;
unsigned totalNamedLibfuncs=0;

userfunc* userFuncs;
unsigned  totalUserFuncs=0;

unsigned int totalInstruction=0;
unsigned int currInstruction=0;
instruction * instructionArray;

unsigned int pithnonen;



unsigned consts_newstring (char* s);
unsigned consts_newnumber (double n);
unsigned   libfuncs_newfunc(char* s);
unsigned userfuncs_newfunc(SymbolTableElement *UserF);

void emitInstruction(instruction * t);


void make_operand(struct expr *, vmarg *);
void make_numberoperand (vmarg* arg, double val);
void make_booloperand (vmarg* arg, unsigned val);
void make_retvaloperand (vmarg* arg);


typedef struct incomplete_jump incomplete_jump;

struct incomplete_jump {
    unsigned instrNo;     
    unsigned iaddress;  
    incomplete_jump* next; 
};

incomplete_jump* ij_head = (incomplete_jump*) 0;
unsigned ij_total = 0;









void generate(vmopcode opcode,struct quad * quad){
  
    instruction * t =(instruction* )malloc(sizeof(instruction));
    assert(t!=NULL);
   
    t->arg1=(vmarg*)malloc(sizeof(vmarg));
    t->arg2=(vmarg*)malloc(sizeof(vmarg));
    t->result=(vmarg*)malloc(sizeof(vmarg));
   
    t->opcode= opcode;
    
  
    if(quad!=NULL){
        if(quad->arg1!=NULL){
          
            make_operand(quad->arg1,t->arg1);
            
        }else{
         
            t->arg1->type=-1;
        }
        
        if(quad->arg2!=NULL){
           
            make_operand(quad->arg2,t->arg2);
        }else{
             t->arg2->type=-1;
        }
        

        if(quad->result!=NULL){
            make_operand(quad->result,t->result);
         
        }else{
             t->result->type=-1;
        }
      
        quad->taddress = currInstruction;
        emitInstruction(t);
    }
   
}


void generate_relational(vmopcode opcode,struct quad * quad){
    instruction * t =(instruction* )malloc(sizeof(instruction));
    assert(t!=NULL);
    t->arg1=(vmarg*)malloc(sizeof(vmarg));
    t->arg2=(vmarg*)malloc(sizeof(vmarg));
    t->result=(vmarg*)malloc(sizeof(vmarg));
    t->opcode= opcode;

    if(quad!=NULL){
        if(quad->arg1!=NULL){
           
            make_operand(quad->arg1,t->arg1);
        }else{
            t->arg1->type=-1;
        }
        
        if(quad->arg2!=NULL){
           
            make_operand(quad->arg2,t->arg2);
        }else{
             t->arg2->type=-1;
        }
    }

    t->result->type=label_a;
    
    if(quad->label<pithnonen){
        
        t->result->val=quad_array[quad->label].taddress;
    }else{
        add_incomplete_jump(currInstruction,quad->label);
    }

    quad->taddress=currInstruction;
    emitInstruction(t);
}


void patch_incomplete_jumps()
{
    incomplete_jump *current_ij= ij_head;
    while( current_ij )
    {
        if(current_ij->iaddress == currQuad)
        {
            instructionArray[current_ij->instrNo].result->val = currInstruction;
        }
        else
        {
            instructionArray[current_ij->instrNo].result->val = quad_array[current_ij->iaddress].taddress;
        }
        current_ij = current_ij->next;
    }
    return;
}


void add_incomplete_jump (unsigned instrNo, unsigned iaddress){
    incomplete_jump *newnode = (incomplete_jump*)malloc(sizeof(incomplete_jump));

    newnode->instrNo = instrNo;
    newnode->iaddress = iaddress;

    newnode->next = ij_head;
    ij_head = newnode;
    ij_total++;

    return;
}


void emitInstruction(instruction * t){
    if(totalInstruction==currInstruction){
        expand_instruction();
    }

    instruction *instr;
    instr = instructionArray + currInstruction++;

    instr->opcode = t->opcode;
    instr->arg1 = t->arg1;
    instr->arg2 = t->arg2;
    instr->result = t->result;
    
    instr->srcLine = t->srcLine;

    return;



}




void expand_instruction(){
	instruction *newinstructions=(instruction *)malloc(NEW_SIZE);

	if (instructionArray != NULL)
	    memcpy(newinstructions, instructionArray, CURR_SIZE);

	free(instructionArray);

	instructionArray= newinstructions;
	totalInstruction=totalInstruction+EXPAND_SIZE;


}



void make_operand (struct expr* e, vmarg* arg) {
  assert(e!=NULL);

    switch (e->type) {

        /* All those below use a variable for storage */
        case var_e:
        arg->val=e->sym->offset;
        arg->sym=e->sym;
        if(e->sym->type==LOKAL){
            arg->type=local_a;
        }else if(e->sym->type==GLOBAL){
            arg->type=global_a;
        }else if(e->sym->type==FORMAL){
            arg->type=formal_a;
        }
        break;
        case tableitem_e:
        case arithexpr_e:
        case boolexpr_e:
        /*case newtable_e:{

            arg->val = e->sym->offset;

            switch (e->sym->space) {
                case programvar:    arg->type = global_a; break;
                case functionlocal: arg->type = local_a;  break;
                case formalarg:     arg->type = formal_a; break;
                default: assert(0);
            }
            break;
        }*/

        case assignexpr_e:
            arg->val=e->sym->offset;
            
            arg->sym=e->sym;
            if(e->sym->type==LOKAL){
                arg->type=local_a;
            }else if(e->sym->type==GLOBAL){
                arg->type=global_a;
            }else if(e->sym->type==FORMAL){
                arg->type=formal_a;
            }
            break;
        /* Constants */
        case constbool_e:
            arg->val = e->boolConst;
            arg->type = bool_a;
            break;

        case const_string_e:
            arg->val = consts_newstring(e->strConst);
            arg->type = string_a;
            break;
    

        case constdouble_e: 
            arg->val = consts_newnumber(e->doubleConst);
            arg->type = number_a;
            break;
        

        case constint_e: 
        
            arg->val = consts_newnumber(e->intConst);
            arg->type = number_a;
            break;
        

        case nil_e:
            arg->type = nil_a;
            break;

        /* Functions */
       case programfunc_e: {
        
      
            arg->type = userfunc_a;
            
            int index = userfuncs_lookup_by_name(e->sym->name);
            if (index >= 0) {
                arg->val = (unsigned)index;
            } else {
                arg->val = userfuncs_newfunc(e->sym);
            }
            arg->sym=e->sym;
            break;
        }

       case libraryfunc_e: {
           
            arg->type = libfunc_a;
         
            int index = libfuncs_lookup_by_name(e->sym->name);
            if (index >= 0) {
                arg->val = (unsigned)index;
            } else {
                arg->val = libfuncs_newfunc(e->sym->name);
            }
            arg->sym=e->sym;
            break;
        }

        default:
        arg->type=-1;
        
}
}


void make_numberoperand (vmarg* arg, double val) {
    arg->val = consts_newnumber(val);
    arg->type = number_a;
}

void make_booloperand (vmarg* arg, unsigned val) {
    arg->val = val;
    arg->type = bool_a;
}

void make_retvaloperand (vmarg* arg) {
    arg->type = retval_a;
}

void generate_all(){
    
    for(pithnonen=0;pithnonen<currQuad;pithnonen++){
     
        (*generators_t[quad_array[pithnonen].op]) (quad_array+pithnonen);
       
    }

    patch_incomplete_jumps();
}


unsigned consts_newnumber(double val){
    if(!totalNumConsts){
        numConsts=(double *)malloc (sizeof(double));
    }else{
       numConsts = (double *) realloc(numConsts, ((totalNumConsts)+1)*sizeof(double) );
    }
    numConsts[totalNumConsts++] = val;
    return totalNumConsts - 1;
}

unsigned consts_newstring(char *val){
    if (!totalStringConsts){
	stringConsts = (char**) malloc (sizeof(char*) );
    }
    else{
	stringConsts = (char **) realloc(stringConsts, ((totalStringConsts)+1)*sizeof(char*) );
    }

    stringConsts[totalStringConsts++] = strdup(val);

    return totalStringConsts -1;
}


unsigned userfuncs_newfunc(SymbolTableElement *UserF){
 assert(UserF && UserF->name && UserF->taddress);

    int exists = userfuncs_lookup_by_name(UserF->name);
    if (exists != -1) return exists;

    if (!totalUserFuncs) {
        userFuncs = malloc(sizeof(userfunc));
    } else {
        userFuncs = realloc(userFuncs, (totalUserFuncs + 1) * sizeof(userfunc));
    }

    userFuncs[totalUserFuncs].address = UserF->taddress;
    userFuncs[totalUserFuncs].localSize = UserF->FuncVarNumber;
    userFuncs[totalUserFuncs].id = strdup(UserF->name);

    return totalUserFuncs++;
}


int userfuncs_lookup_by_name(const char* name) {
    assert(name != NULL);

    for (unsigned i = 0; i < totalUserFuncs; ++i) {
        if (strcmp(userFuncs[i].id, name) == 0) {
            return i;
        }
    }

    return -1; // ή return UINT_MAX αν προτιμάς unsigned
}




unsigned libfuncs_newfunc(char *id){

    int exists = libfuncs_lookup_by_name(id);
    if (exists != -1) return exists;
    if (!totalNamedLibfuncs){
	namedLibfuncs = (char**) malloc (sizeof(char *) );
    }
    else{
	namedLibfuncs = (char **) realloc(namedLibfuncs, ((totalNamedLibfuncs)+1)*sizeof(char*) );
    }

    namedLibfuncs[totalNamedLibfuncs++] = strdup(id);
    return totalNamedLibfuncs-1;
}




int libfuncs_lookup_by_name(const char* name) {
    assert(name != NULL);

    for (unsigned i = 0; i < totalNamedLibfuncs; ++i) {
        if (strcmp(namedLibfuncs[i], name) == 0) {
            return i;
        }
    }

    return -1; // ή return UINT_MAX αν προτιμάς unsigned
}

void generate_ADD(struct quad* q)
{

    generate(add_v, q);
    return;
}
void generate_SUB(struct quad* q)
{
  generate(sub_v, q);
  return;
}
void generate_MUL(struct quad* q)
{
  generate(mul_v, q);
  return;
}
void generate_DIV(struct quad* q)
{
  generate(div_v, q);
  return;
}
void generate_MOD(struct quad* q)
{
  generate(mod_v, q);
  return;
}

void generate_NEWTABLE(struct quad* q)
{
  generate(newtable_v, q);
  return;
}
void generate_TABLEGETELEM(struct quad* q)
{
  generate(tablegetelem_v, q);
  return;
}
void generate_TABLESETELEM(struct quad* q)
{
  generate(tablesetelem_v, q);
  return;
}
void generate_ASSIGN(struct quad* q)
{
    
  generate(assign_v, q);
  return;
}

void generate_NOP(struct quad* q)
{
 
}
void generate_JUMP(struct quad* q)
{
 
  generate_relational(jump_v, q);
  return;
}


void generate_IF_EQ(struct quad* q)
{

    generate_relational(jeq_v, q);
  return;

}
void generate_UMINUS(struct quad *q)
{

}

void generate_IF_NOTEQ(struct quad* q)
{

   generate_relational(jne_v, q);
  return;

}
void generate_IF_GREATER(struct quad* q)
{

  generate_relational(jgt_v, q);
  return;

}
void generate_IF_GREATEREQ(struct quad* q)
{
    generate_relational(jge_v, q);
  return;

}
void generate_IF_LESS(struct quad* q)
{
 generate_relational(jlt_v, q);
  return;

}
void generate_IF_LESSEQ(struct quad* q)
{

 generate_relational(jle_v, q);
  return;

}


void generate_AND(struct quad* q)
{
  return;
}
void generate_NOT(struct quad* q)
{
  return;
}
void generate_OR(struct quad* q)
{
  return;
}





 void generate_PARAM(struct quad* q)
{
  assert(q!=NULL);
  assert(q->arg1!=NULL);
  instruction *t = (instruction *)malloc(sizeof(instruction));
  t->arg1=(vmarg*)malloc(sizeof(vmarg));
  assert(t);
  q->taddress = currInstruction;
  t->opcode = pusharg_v;
  t->arg2 = NULL;
  t->result = NULL;
  make_operand(q->arg1,t->arg1);
 
  emitInstruction(t);
  return;
}

void generate_CALL(struct quad* q)
{

  instruction *t = (instruction *)malloc(sizeof(instruction));
  t->result=(vmarg*)malloc(sizeof(vmarg));
  t->opcode = call_v;
  q->taddress = currInstruction;
  make_operand(q->result,t->result);
  t->arg2 = NULL;
  t->arg1 = NULL;
  emitInstruction(t);
  return;
}

void generate_GETRETVAL(struct quad* q)
{
  instruction *t = (instruction *)malloc(sizeof(instruction));
  t->result=(vmarg*)malloc(sizeof(vmarg));
t->arg1=(vmarg*)malloc(sizeof(vmarg));
  t->opcode = assign_v;
  q->taddress = currInstruction;
  make_operand(q->result,t->result);

  t->arg1 = (vmarg *) malloc (sizeof(vmarg) );
  make_retvaloperand(t->arg1);
  t->arg2 = NULL;

 emitInstruction(t);
  return;
}

void generate_FUNCSTART(struct quad* q)
{
  
  instruction *t = (instruction *)malloc(sizeof(instruction));
  instruction *fj = (instruction *)malloc(sizeof(instruction));
  t->result=(vmarg*)malloc(sizeof(vmarg));
  fj->opcode = jump_v;
  fj->result = (vmarg *) malloc (sizeof(vmarg) );
  fj->result->type = label_a;
  fj->arg1 = NULL;
  fj->arg2 = NULL;
  emitInstruction(fj);  
 
  
  q->taddress = currInstruction;
  assert(q->result->sym!=NULL);
  q->result->sym->taddress = currInstruction;///update the taddress in quad and symbolnode

									///before we insert an item to userfunc table

  FunctionPush(q->result->sym);///add to top of stack

  t->opcode = funcenter_v;
                           
  t->arg2 = NULL;
  t->arg1 = NULL;
  make_operand(q->result,t->result);
  
  assert(q->result->sym!=NULL);
  t->result->val = userfuncs_newfunc(q->result->sym);///add function to function table
													///and assign the index to ->val.

  emitInstruction(t);

  return;
}

void generate_RETURN(struct quad* q)
{
  instruction *t = (instruction *)malloc(sizeof(instruction));
  instruction *tj = (instruction *)malloc(sizeof(instruction));
 t->result=(vmarg*)malloc(sizeof(vmarg));
 t->arg1==(vmarg*)malloc(sizeof(vmarg));
  q->taddress = currInstruction;

  t->opcode = assign_v;
  make_retvaloperand(t->result);
  make_operand(q->result,t->arg1);
  t->arg2 = NULL;
  emitInstruction(t);


  AddtoTopReturnList(currInstruction);///add this label to the Return List
  tj->opcode = jump_v;

  tj->result = (vmarg *) malloc (sizeof(vmarg) );
  tj->result->type = label_a;
  tj->arg1 = NULL;
  tj->arg2 = NULL;
  emitInstruction(tj);
  return;
}

void generate_FUNCEND(struct quad* q)
{
  instruction *t = (instruction *)malloc(sizeof(instruction));
 t->result=(vmarg*)malloc(sizeof(vmarg));
  q->taddress = currInstruction;
  PatchReturnJumps();///patch all jumps and pop the stack
  
  t->opcode = funcexit_v;
  t->arg2 = NULL;
  t->arg1 = NULL;
  make_operand(q->result,t->result);
  //t->result->val = q->taddress;
  

  
  emitInstruction(t);

  return;
}


funcStack* FunctionPop(){
	funcStack *PopItem;

	if (!FunctionStack)
		return NULL;

	PopItem = FunctionStack;
	FunctionStack = FunctionStack->next;

	return PopItem;
}

void FunctionPush(SymbolTableElement*FuncSym){
	funcStack *tmpHead;

	///create newnode
	funcStack *newnode = (funcStack *) malloc( sizeof(funcStack) );
	newnode->sym = FuncSym;
	newnode->returnHead = NULL;
	newnode->StartJump = currInstruction-1;//needed to patch the jump before the funcenter

	///add to top
	tmpHead = FunctionStack;
	newnode->next = tmpHead;
	FunctionStack = newnode;

	return;
}

void AddtoTopReturnList(int label){
	returnList *RetListHead = FunctionStack->returnHead;

	///create newnode
	returnList *newnode = (returnList*) malloc (sizeof(returnList) );
	newnode->label = label;

	///add to head
	newnode->next = RetListHead;
	FunctionStack->returnHead = newnode;

	return;
}

void PatchReturnJumps(){
	funcStack *topFunc;
	returnList *TopRetList;

	topFunc = FunctionPop();///Delete Top and Keep it for now
	TopRetList = topFunc->returnHead;///to make the backpatch

	for(;TopRetList!=NULL;TopRetList=TopRetList->next){

			instructionArray[TopRetList->label].result->val = currInstruction;
	}
	instructionArray[topFunc->StartJump].result->val = currInstruction+1;//Finally patch the jump before the FuncEnter 
}


void print_instruction()
{
	int j=0;
	instruction *tmp = instructionArray;

	printf("\n\nLine \tOpCode \t\tResult \t\tArg1 \t\tArg2\n\n");
	while(j < currInstruction){

		printf("%d:\t",j);
		tmp= instructionArray+j++;
		switch(tmp->opcode)
		{
			case assign_v:
				printf("%s\t\t", "ASSIGN");
				break;
			case add_v:
				printf("%s\t\t", "ADD");
				break;
			case sub_v:
				printf("%s\t\t", "SUB");
				break;
			case mul_v:
				printf("%s\t\t", "MUL");
				break;
			case div_v:
				printf("%s\t\t", "DIV");
				break;
			case mod_v:
				printf("%s\t\t", "MOD");
				break;
			case and_v:
				printf("%s\t\t", "AND");
				break;
			case or_v:
				printf("%s\t\t", "OR");
				break;
			case not_v:
				printf("%s\t\t", "NOT");
				break;
			case jeq_v:
				printf("%s\t\t", "JEQ");
				break;
			case jne_v:
				printf("%s\t\t", "JNE");
				break;
			case jgt_v:
				printf("%s\t\t", "JGT");
				break;
			case jlt_v:
				printf("%s\t\t", "JLT");
				break;
			case jge_v:
				printf("%s\t\t", "JGE");
				break;
			case jle_v:
				printf("%s\t\t", "JLE");
				break;
			case call_v:
				printf("%s\t\t", "CALL");
				break;
			case funcenter_v:
				printf("%s\t", "FUNCENTER");
				break;
			case funcexit_v:
				printf("%s\t", "FUNCEXIT");
				break;
			case newtable_v:
				printf("%s\t", "NEWTABLE");
				break;
			case tablegetelem_v:
				printf("%s\t", "TABLEGETLEM");
				break;
			case tablesetelem_v:
				printf("%s\t", "TABLESETLEM");
				break;
			case pusharg_v:
				printf("%s\t\t", "PUSHARG");
				break;
			case nop_v:
				printf("%s\t\t", "NOP");
				break;
			case jump_v:
				printf("%s\t\t", "JUMP");
				break;
			default:
				printf("\t*******\n");
				break;
		}

		if(tmp->result!=NULL)
		      print_Args(tmp->result);
		else	printf("\t\t");
		if(tmp->arg1!=NULL)
		      print_Args(tmp->arg1);
		else	printf("\t\t");
		if(tmp->arg2!=NULL)
		      print_Args(tmp->arg2);
		else	printf("\t\t");
		printf("\n");
	}
	printf("\n");
	///TestPrintAllTables(stderr, stringConsts, totalStringConsts, NumConsts, totalNumConsts, nameLibfuncs, totalNamedLibfuncs, userFuncs, totalUserFuncs);
  Write_Binary_Code();
	
}


void print_Args(vmarg *arg)
{
  
  switch(arg->type)
			{
				case label_a:
    
					printf("0%d(label)%d\t",arg->type ,arg->val);
					break;
				case global_a:
					printf("0%d(global)%d:%s\t",arg->type, arg->val,arg->sym->name);
					break;
				case formal_a:
					printf("0%d(formal)%d:%s\t",arg->type, arg->val,arg->sym->name);
					break;
				case local_a:
					printf("0%d(local)%d:%s\t",arg->type, arg->val,arg->sym->name);
					break;
				case number_a:
					printf("0%d(number)%d:%.1lf\t",arg->type, arg->val,numConsts[arg->val]);
					break;
				case string_a:
					printf("0%d(string)%d:%s\t",arg->type, arg->val,stringConsts[arg->val] );
					break;
				case bool_a:
					printf("0%d(boolean)%d:",arg->type, arg->val);
					if(arg->val)
					  printf("true\t");
					else
					  printf("false;\t");
					break;
				case nil_a:
					printf("0%d(nil)%d:nil\t",arg->type,arg->val);
					break;
				case userfunc_a:
					printf("0%d(userfunc)%d:%s\t", arg->type, arg->val, arg->sym->name);
					break;
				case libfunc_a:
					printf("0%d(libfunc)%d:%s\t",arg->type, arg->val, namedLibfuncs[arg->val]);
					break;
				case retval_a:
					printf("%d(retval)%d:\t",arg->type, arg->val);
					break;
				default:
					printf ("\t*****\t");
					break;
			}

}



void Write_Binary_Code(){

	FILE* bin = NULL;
	
	int tmpCurrInst=0, i;
	instruction * p;

	bin = fopen("BinaryCode.abc", "wb");
	if(!bin)
		fprintf(stderr, "Error, in opening the Binary File.\n");

	


	if (fwrite(&totalStringConsts,sizeof(int),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	for(i=0; i<totalStringConsts; i++){
		if (fwrite(&stringConsts[i],sizeof(char *),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	}

	if (fwrite(&totalNumConsts,sizeof(int),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	for(i=0; i<totalNumConsts; i++){
		if (fwrite(&numConsts[i],sizeof(double),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	}

	if (fwrite(&totalNamedLibfuncs,sizeof(int),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	for(i=0; i<totalNamedLibfuncs; i++){
		if (fwrite(&namedLibfuncs[i],sizeof(char *),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	}

	if (fwrite(&totalUserFuncs,sizeof(int),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	for(i=0; i<totalUserFuncs; i++){

		if (fwrite(&userFuncs[i].id,sizeof(char *),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
		if (fwrite(&userFuncs[i].address,sizeof(int),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
		if (fwrite(&userFuncs[i].localSize,sizeof(int),1,bin)!=1)
		  fprintf(stderr, "Error, while writing in the Binary file.\n");
	}

	 //print the number of instructions
	fwrite(&currInstruction, sizeof(unsigned int), 1, bin);
	p = instructionArray;
	while(tmpCurrInst < currInstruction){

		///Opcode
		if (fwrite(&(p->opcode),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");

		///result

		if (p->result)
		{
			if (fwrite(&(p->result->type),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");

			if (fwrite(&(p->result->val),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");
		}

		///arg1

		if(p->arg1)
		{
			if (fwrite(&(p->arg1->type),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");

			if (fwrite(&(p->arg1->val),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");
		}

		///arg2

		if(p->arg2)
		{
			if (fwrite(&(p->arg2->type),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");

			if (fwrite(&(p->arg2->val),sizeof(int),1,bin)!=1)
				fprintf(stderr, "Error, while writing in the Binary file.\n");
		}

		p+=1;
		tmpCurrInst++;
	}

	if(bin)	fclose(bin);
}