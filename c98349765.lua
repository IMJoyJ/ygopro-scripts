--第19層『襲来干渉！漆黒の超量士！！』
-- 效果：
-- ①：可以从以下效果选择1个发动（这个卡名的以下效果1回合各能选择1次）。
-- ●以场上1只攻击表示怪兽为对象才能发动。那只怪兽变成守备表示。
-- ●自己场上有「超级量子」怪兽存在的场合才能发动。原本属性相同的怪兽不在自己场上存在的1只「超级量子」怪兽从卡组守备表示特殊召唤。
-- ●从卡组把1张「超级量子」陷阱卡在自己场上盖放。这个效果盖放的卡在盖放的回合也能发动。
local s,id,o=GetID()
-- 注册第19层『袭来干涉！漆黑的超级量子战士！！』的初始效果：3选1陷阱卡效果，各选项1回合各能选择1次。
function s.initial_effect(c)
	-- ①：可以从以下效果选择1个发动（这个卡名的以下效果1回合各能选择1次）。●以场上1只攻击表示怪兽为对象才能发动。那只怪兽变成守备表示。●自己场上有「超级量子」怪兽存在的场合才能发动。原本属性相同的怪兽不在自己场上存在的1只「超级量子」怪兽从卡组守备表示特殊召唤。●从卡组把1张「超级量子」陷阱卡在自己场上盖放。这个效果盖放的卡在盖放的回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义第1个选项的对象过滤函数：处于攻击表示且可以改变表示形式。
function s.posfilter(c)
	return c:IsAttackPos() and c:IsCanChangePosition()
end
-- 定义自己场上有「超级量子」怪兽存在的检查过滤函数。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xdc)
end
-- 定义原本属性查重过滤函数：表侧表示且原本属性包含指定属性 att。
function s.attfilter(c,att)
	return c:IsFaceup() and c:GetOriginalAttribute()&att~=0
end
-- 定义第2个选项的特召过滤函数：属于「超级量子」、能守备表示特殊召唤，且自己场上不存在原本属性相同的表侧怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xdc) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 确认自己场上不存在与候选怪兽原本属性相同的表侧怪兽。
		and not Duel.IsExistingMatchingCard(s.attfilter,tp,LOCATION_MZONE,0,1,nil,c:GetOriginalAttribute())
end
-- 定义第3个选项的盖放过滤函数：属于「超级量子」的陷阱卡且可以盖放。
function s.setfilter(c)
	return c:IsSetCard(0xdc) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- 定义卡片发动时的选项判断、次数限制登记与取对象函数：按各选项条件与当回合标识动态决定可选分支。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验缺少位置限定 chkc:IsLocation(LOCATION_MZONE)。经核查 ocgcore 源码，card::is_capable_change_position_by_effect 仅排除连接怪兽而不检查区域，而 card::is_position(POS_ATTACK) 为位掩码判断（POS_FACEUP=0x5 与 POS_ATTACK=0x3 有重叠），因此魔陷区、墓地、除外区等非怪兽区中以表侧表示存在的非连接怪兽卡也会令 s.posfilter(chkc) 返回 true，可能导致暗迁士等转对象效果将对象非法转移至非怪兽区。应补充 chkc:IsLocation(LOCATION_MZONE)。
	if chkc then return e:GetLabel()==1 and chkc:IsType(TYPE_MONSTER) and s.posfilter(chkc) end
	-- 计算自己魔法与陷阱区域的可用空位数。
	local ct=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then ct=ct-1 end
	-- 检查双方怪兽区是否存在可作为第1个选项对象的攻击表示怪兽。
	local b1=Duel.IsExistingTarget(s.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 在不检查代价时放行，或在检查代价时确认本回合尚未选择过第1个选项（标识 id 为0）。
		and (not e:IsCostChecked() or Duel.GetFlagEffect(tp,id)==0)
	-- 检查自己主要怪兽区域是否至少有1个空位。
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组中是否存在符合第2个选项条件的「超级量子」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
		and (not e:IsCostChecked()
			-- 检查本回合尚未选择过第2个选项（标识 id+o 为0）且自己场上有表侧「超级量子」怪兽。
			or Duel.GetFlagEffect(tp,id+o)==0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil))
	-- 检查有可用魔陷区空位且卡组存在可盖放的「超级量子」陷阱卡。
	local b3=ct>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil)
		-- 在不检查代价时放行，或在检查代价时确认本回合尚未选择过第3个选项（标识 id+o*2 为0）。
		and (not e:IsCostChecked() or Duel.GetFlagEffect(tp,id+o*2)==0)
	if chk==0 then return b1 or b2 or b3 end
	local op=0
	if b1 or b2 or b3 then
		-- 让玩家从当前可用的选项中选择1个效果发动。
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),1},  --"改变表示形式"
			{b2,aux.Stringid(id,2),2},  --"特殊召唤"
			{b3,aux.Stringid(id,3),3})  --"盖放陷阱"
	end
	e:SetLabel(op)
	if op==1 then
		if e:IsCostChecked() then
			-- 为玩家注册本回合已使用第1个选项的标识效果。
			Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
			e:SetCategory(CATEGORY_POSITION)
		end
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		-- 向玩家发出选择要改变表示形式的怪兽的界面提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
		-- 让玩家选择双方怪兽区1只攻击表示且可改变表示形式的怪兽作为连锁对象。
		Duel.SelectTarget(tp,s.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	elseif op==2 then
		if e:IsCostChecked() then
			-- 为玩家注册本回合已使用第2个选项的标识效果。
			Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END,0,1)
			e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		end
		e:SetProperty(0)
		-- 向引擎登记本效果将从卡组特殊召唤1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	elseif op==3 then
		if e:IsCostChecked() then
			-- 为玩家注册本回合已使用第3个选项的标识效果。
			Duel.RegisterFlagEffect(tp,id+o*2,RESET_PHASE+PHASE_END,0,1)
			e:SetCategory(CATEGORY_SSET)
		end
		e:SetProperty(0)
	end
end
-- 定义卡片效果处理函数：依据发动时选择的选项标签，分别执行变守备表示、卡组守备特召或卡组盖放并赋予当回合可发动效果。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		-- 获取第1个选项指定的对象怪兽。
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToChain() and tc:IsAttackPos() then
			-- 将目标怪兽改变为表侧守备表示。
			Duel.ChangePosition(tc,POS_FACEUP_DEFENSE)
		end
	elseif e:GetLabel()==2 then
		-- 若自己怪兽区已无空位则结束处理。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向玩家发出选择要特殊召唤的卡的界面提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己卡组选择1只满足条件（原本属性不重复）的「超级量子」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽以表侧守备表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	elseif e:GetLabel()==3 then
		-- 向玩家发出选择要盖放的卡的界面提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		-- 让玩家从自己卡组选择1张可盖放的「超级量子」陷阱卡。
		local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
		local tc=g:GetFirst()
		-- 将选中的陷阱卡盖放到自己场上并判断是否盖放成功。
		if tc and Duel.SSet(tp,tc)~=0 then
			-- 这个效果盖放的卡在盖放的回合也能发动。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,4))  --"适用「第19层『袭来干涉！漆黑的超级量子战士！！』」的效果来发动"
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
			e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
