--ヴァルモニカ・インヴィターレ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从以下效果选1个适用。
-- ●从卡组把1只「异响鸣」怪兽特殊召唤。这张卡的发动后，直到回合结束时自己不能把「异响鸣」怪兽以外的场上的怪兽的效果发动。
-- ●自己场上有灵摆怪兽以外的「异响鸣」怪兽存在的场合，从卡组选2只卡名不同的「异响鸣」灵摆怪兽，那之内的1只加入手卡，另1只表侧加入额外卡组。
local s,id,o=GetID()
-- 初始化卡片效果：注册①的卡片发动效果，包含1回合1张的誓约限制。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从以下效果选1个适用。●从卡组把1只「异响鸣」怪兽特殊召唤。这张卡的发动后，直到回合结束时自己不能把「异响鸣」怪兽以外的场上的怪兽的效果发动。●自己场上有灵摆怪兽以外的「异响鸣」怪兽存在的场合，从卡组选2只卡名不同的「异响鸣」灵摆怪兽，那之内的1只加入手卡，另1只表侧加入额外卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOEXTRA+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 特召过滤函数：筛选可以特殊召唤的「异响鸣」怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1a3) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 检索过滤函数：筛选能加入手卡或能表侧加入额外卡组的「异响鸣」灵摆怪兽。
function s.thfilter(c,tp)
	return c:IsSetCard(0x1a3) and c:IsType(TYPE_PENDULUM)
		and (c:IsAbleToExtra() or c:IsAbleToHand())
end
-- 场上条件过滤函数：筛选自己场上表侧表示且非灵摆的「异响鸣」怪兽。
function s.cfilter(c)
	return not c:IsType(TYPE_PENDULUM) and c:IsSetCard(0x1a3) and c:IsFaceup()
end
-- e1的发动目标函数：分别检查选项1（卡组特召）与选项2（检索并送额外）是否满足发动条件。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组中所有符合检索/送额外候选条件的「异响鸣」灵摆怪兽组。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 判定选项1条件之一：自己怪兽区域存在可用空格。
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 判定选项1条件之二：自己卡组存在可特殊召唤的「异响鸣」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	local b2=g:CheckSubGroup(s.Group,2,2)
		-- 判定选项2条件之二：自己怪兽区域存在表侧表示且非灵摆的「异响鸣」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
	if chk==0 then return b1 or b2 end
end
-- 配对检查辅助函数：判断该卡可送去额外卡组且剩余那1张卡可加入手卡。
function s.thfilter2(c,g)
	return c:IsAbleToExtra() and g:FilterCount(Card.IsAbleToHand,c)==1
end
-- 子组检查函数：要求选出的2张灵摆怪兽卡名不同且存在至少一种“1张入手、另1张表侧送额外”的合法分配。
function s.Group(g)
	-- 调用aux.dncheck校验卡名互不相同，并确认s.thfilter2过滤后的合法分配数不为0。
	return aux.dncheck(g) and g:FilterCount(s.thfilter2,nil,g)~=0
end
-- e1的处理函数：重新判定可用分支并让玩家选择选项，分别执行卡组特召加自肃或选2只分别入手与表侧送额外。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新获取自己卡组中符合候选条件的「异响鸣」灵摆怪兽组。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 重新判定选项1条件之一：自己怪兽区域存在可用空格。
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 重新判定选项1条件之二：自己卡组存在可特殊召唤的「异响鸣」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	local b2=g:CheckSubGroup(s.Group,2,2)
		-- 重新判定选项2条件之二：自己怪兽区域存在表侧表示且非灵摆的「异响鸣」怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
	local op=0
	if b1 and b2 then
		-- 两项皆可时让玩家在“特殊召唤”与“加入手卡”之间选择。
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))+1  --"特殊召唤/加入手卡"
	elseif b1 then
		-- 仅选项1可用时提示选择“特殊召唤”。
		op=Duel.SelectOption(tp,aux.Stringid(id,1))+1  --"特殊召唤"
	elseif b2 then
		-- 仅选项2可用时提示选择“加入手卡”。
		op=Duel.SelectOption(tp,aux.Stringid(id,2))+2  --"加入手卡"
	end
	if op==1 then
		-- 向自己发送选择特殊召唤怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让自己从卡组选择1只可特殊召唤的「异响鸣」怪兽。
		local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if sg:GetCount()>0 then
			-- 将选中的「异响鸣」怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 这张卡的发动后，直到回合结束时自己不能把「异响鸣」怪兽以外的场上的怪兽的效果发动。（以及选项2的选2只分别入手、表侧送额外逻辑；注：第70行自肃注册缺少EFFECT_TYPE_ACTIVATE守卫，见YGO393）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE)
		e1:SetTargetRange(1,0)
		e1:SetValue(s.aclimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向自己注册直到回合结束时限制发动场上非「异响鸣」怪兽效果的自肃效果。【脚本缺陷/YGO393】卡文为「这张卡的发动后，直到回合结束时…」，但在注册自肃效果前缺少if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end守卫。若此卡效果被其他卡复制发动（不视为这张卡的发动，参见官方FAQ fid=13398/22173），仍会错误地对玩家施加该发动限制。
		Duel.RegisterEffect(e1,tp)
	elseif op==2 then
		-- 向自己发送从卡组选择2只灵摆怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:SelectSubGroup(tp,s.Group,false,2,2)
		-- 向自己发送从中选择1张加入手卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local tc=sg:FilterSelect(tp,Card.IsAbleToHand,1,1,nil):GetFirst()
		-- 以效果原因将选中的1只灵摆怪兽加入手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的那只灵摆怪兽。
		Duel.ConfirmCards(1-tp,tc)
		sg:RemoveCard(tc)
		-- 以效果原因将剩余另1只灵摆怪兽表侧表示送入额外卡组。
		Duel.SendtoExtraP(sg,nil,REASON_EFFECT)
	end
end
-- 自肃效果的发动限制函数：禁止发动位于怪兽区域且卡名不含「异响鸣」字段的怪兽效果。
function s.aclimit(e,re,tp)
	local c=re:GetHandler()
	return not c:IsSetCard(0x1a3) and re:IsActiveType(TYPE_MONSTER) and c:IsLocation(LOCATION_MZONE)
end
