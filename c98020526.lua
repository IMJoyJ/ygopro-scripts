--セイヴァー・ミラージュ
-- 效果：
-- ①：自己场上的表侧表示的「星尘龙」或者有那个卡名记述的同调怪兽为让自己的卡的效果发动而从场上离开的场合或者因自己的卡的效果从场上离开的场合才能发动。从以下效果选1个适用。这个回合，自己的「救世幻象」的效果不能有相同效果适用。
-- ●选那1只怪兽特殊召唤。
-- ●从对方的场上·墓地选1只怪兽除外。
-- ●这个回合，自己受到的全部伤害变成一半。
function c98020526.initial_effect(c)
	-- 注册卡片记述关系：标记这张卡的效果文本上记载有「星尘龙」（44508094）的卡名
	aux.AddCodeList(c,44508094)
	-- ①（永续陷阱卡常规发动）：仅将这张卡翻开表侧表示放置在魔法与陷阱区域
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98020526,3))  --"发动"
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上的表侧表示的「星尘龙」或者有那个卡名记述的同调怪兽为让自己的卡的效果发动而从场上离开的场合或者因自己的卡的效果从场上离开的场合才能发动。从以下效果选1个适用。这个回合，自己的「救世幻象」的效果不能有相同效果适用。●选那1只怪兽特殊召唤。●从对方的场上·墓地选1只怪兽除外。【缺陷提示】e2（以及克隆的 e3）的 SetCategory 漏写了 CATEGORY_REMOVE（详见第88行诊断）。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c98020526.condition)
	e2:SetTarget(c98020526.target)
	e2:SetOperation(c98020526.activate)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(98020526,4))  --"发动并使用效果"
	e3:SetType(EFFECT_TYPE_ACTIVATE)
	c:RegisterEffect(e3)
end
-- 定义离场诱发筛选函数 cfilter：原本由自己控制、表侧表示在场上、是「星尘龙」或记述「星尘龙」卡名的同调怪兽、且因自己的卡的效果或为让自己的卡的效果发动（REASON_COST+REASON_EFFECT 且 rp==tp）而离场的卡
function c98020526.cfilter(c,tp,rp)
	return c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_ONFIELD)
		-- 判定该卡为「星尘龙」（44508094），或者离场前在场上属于同调怪兽且卡文记述有「星尘龙」卡名
		and (c:IsCode(44508094) or c:GetPreviousTypeOnField()&TYPE_SYNCHRO~=0 and aux.IsCodeListed(c,44508094))
		and c:IsReason(REASON_COST+REASON_EFFECT) and rp==tp
end
-- 定义①效果的发动条件 condition：检查离场事件组 eg 中是否存在至少1只满足 cfilter 的怪兽
function c98020526.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c98020526.cfilter,1,nil,tp,rp)
end
-- 定义第一个选项的特殊召唤筛选函数 spfilter：位于墓地或表侧除外区，且可被此效果特殊召唤的怪兽
function c98020526.spfilter(c,e,tp)
	return (c:IsLocation(LOCATION_GRAVE) or (c:IsFaceup() and c:IsLocation(LOCATION_REMOVED))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义第二个选项的除外筛选函数 rfilter：怪兽卡且可以被除外
function c98020526.rfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 定义①效果的 target 函数 target：在发动检测（chk==0）时分别判定三个选项（b1 特召那只怪兽、b2 除外对方怪兽、b3 伤害减半）是否满足各自条件且本回合尚未适用过同名卡的相同选项，任意一项可用即可发动
function c98020526.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 判定选项1可用性 b1：自己主要怪兽区有空位、离场事件组中存在满足 cfilter 且满足 spfilter 的怪兽、且本回合未适用过选项1（FlagEffect 98020526）
		local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and eg:Filter(c98020526.cfilter,nil,tp,rp):IsExists(c98020526.spfilter,1,nil,e,tp) and Duel.GetFlagEffect(tp,98020526)==0
		-- 判定选项2可用性 b2：对方场上或墓地存在至少1只满足 rfilter 的怪兽、且本回合未适用过选项2（FlagEffect 98020527）
		local b2=Duel.IsExistingMatchingCard(c98020526.rfilter,tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil) and Duel.GetFlagEffect(tp,98020527)==0
		-- 判定选项3可用性 b3：本回合未适用过选项3（FlagEffect 98020528）
		local b3=Duel.GetFlagEffect(tp,98020528)==0
		return b1 or b2 or b3
	end
end
-- 定义①效果的处理函数 activate：重新校验三个选项的可用性与王家长眠之谷影响，动态构建可选列表并由玩家选1项执行对应效果，同时登记对应选项的回合标识效果以禁止本回合重复适用
function c98020526.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时重新判定选项1可用性 b1：自己有空位、满足条件的离场怪兽仍可特召、且本回合未适用过选项1
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and eg:Filter(c98020526.cfilter,nil,tp,rp):IsExists(c98020526.spfilter,1,nil,e,tp) and Duel.GetFlagEffect(tp,98020526)==0
	-- 效果处理时重新判定选项2可用性 b2：对方场上或墓地存在满足 rfilter 且不受王家长眠之谷影响的怪兽、且本回合未适用过选项2
	local b2=Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c98020526.rfilter),tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,nil) and Duel.GetFlagEffect(tp,98020527)==0
	-- 效果处理时重新判定选项3可用性 b3：本回合未适用过选项3
	local b3=Duel.GetFlagEffect(tp,98020528)==0
	local off=1
	local ops={}
	local opval={}
	if b1 then
		ops[off]=aux.Stringid(98020526,0)  --"选那1只怪兽特殊召唤"
		opval[off-1]=1
		off=off+1
	end
	if b2 then
		ops[off]=aux.Stringid(98020526,1)  --"从对方的场上·墓地选1只怪兽除外"
		opval[off-1]=2
		off=off+1
	end
	if b3 then
		ops[off]=aux.Stringid(98020526,2)  --"这个回合，自己受到的全部伤害变成一半"
		opval[off-1]=3
		off=off+1
	end
	if off==1 then return end
	-- 向自己发送选择提示：请选择要发动的效果
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EFFECT)  --"请选择要发动的效果"
	-- 让玩家从当前可用的选项列表中选择1个要适用的效果
	local op=Duel.SelectOption(tp,table.unpack(ops))
	if opval[op]==1 then
		local sg=eg:Filter(c98020526.cfilter,nil,tp,rp):Filter(c98020526.spfilter,nil,e,tp)
		if #sg>1 then
			-- 向自己发送选择提示：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			sg=sg:Select(tp,1,1,nil)
		end
		-- 将选中的那1只离场怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		-- 为自己登记回合标识效果 98020526（直到结束阶段），标记本回合「救世幻象」已适用过特殊召唤选项
		Duel.RegisterFlagEffect(tp,98020526,RESET_PHASE+PHASE_END,0,1)
	elseif opval[op]==2 then
		-- 向自己发送选择提示：请选择要除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 优先从对方场上、否则从对方墓地选择1只满足 rfilter 且不受王家长眠之谷影响的怪兽
		local rg=aux.SelectCardFromFieldFirst(tp,aux.NecroValleyFilter(c98020526.rfilter),tp,0,LOCATION_MZONE+LOCATION_GRAVE,1,1,nil)
		-- 对所选的怪兽组 rg 显示被选为对象的视觉提示（不取对象效果的广义选择）
		Duel.HintSelection(rg)
		-- 【真实缺陷 / YGO402】此处执行将对方怪兽除外的效果，但第15行发动型效果 e2（及第24行克隆它的 e3）的 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_GRAVE_ACTION，未包含 CATEGORY_REMOVE。影响：依赖 HasCategory(CATEGORY_REMOVE) 的效果检测或判定无法识别此卡具有除外效果。正确思路：在 e2:SetCategory(...) 中补充 CATEGORY_REMOVE。
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		-- 为自己登记回合标识效果 98020527（直到结束阶段），标记本回合「救世幻象」已适用过除外选项
		Duel.RegisterFlagEffect(tp,98020527,RESET_PHASE+PHASE_END,0,1)
	else
		local c=e:GetHandler()
		-- ●这个回合，自己受到的全部伤害变成一半。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CHANGE_DAMAGE)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetValue(c98020526.damval)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为自己（tp）注册全局字段效果 e1，直到结束阶段结束，将自己受到的所有伤害按 damval 减半
		Duel.RegisterEffect(e1,tp)
		-- 为自己登记回合标识效果 98020528（直到结束阶段），标记本回合「救世幻象」已适用过伤害减半选项
		Duel.RegisterFlagEffect(tp,98020528,RESET_PHASE+PHASE_END,0,1)
	end
end
-- 定义伤害数值修改回调 damval：将传入的伤害值 val 向下取整除以 2
function c98020526.damval(e,re,val,r,rp,rc)
	return math.floor(val/2)
end
