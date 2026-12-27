--依鬼の呪咆
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：可以从以下效果选择1个发动。
-- ●这张卡变成通常怪兽（魔法师族·调整·暗·1星·攻/守0）在怪兽区域特殊召唤（不当作陷阱卡使用）。那之后，可以进行1只同调怪兽的同调召唤。
-- ●自己的场上或墓地有「艮神鬼」怪兽存在的场合，以对方场上1只怪兽为对象才能发动。那只怪兽破坏。
local s,id,o=GetID()
-- 注册卡片初始化效果：创建通常陷阱的发动效果并绑定次数限制、对象检查与处理函数。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：可以从以下效果选择1个发动。●这张卡变成通常怪兽（魔法师族·调整·暗·1星·攻/守0）在怪兽区域特殊召唤（不当作陷阱卡使用）。那之后，可以进行1只同调怪兽的同调召唤。●自己的场上或墓地有「艮神鬼」怪兽存在的场合，以对方场上1只怪兽为对象才能发动。那只怪兽破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件：表侧表示（或在墓地等公开区域）的「艮神鬼」怪兽。
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x1e4) and c:IsType(TYPE_MONSTER)
end
-- 发动时判定并选择选项（1：作为陷阱怪兽特殊召唤；2：破坏对方场上1只怪兽），按所选分支动态设置效果分类与取对象属性并完成选对象与操作信息登记。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	local b1=e:IsCostChecked()
		-- 检查自己怪兽区域是否有空位可用于特殊召唤。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己是否能将这张卡当作「艮神鬼」字段的通常怪兽·调整（魔法师族·暗·1星·攻/守0）特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1e4,TYPES_NORMAL_TRAP_MONSTER+TYPE_TUNER,0,0,1,RACE_SPELLCASTER,ATTRIBUTE_DARK)
	-- 检查自己怪兽区域或墓地是否存在「艮神鬼」怪兽（用于判定第二个分支是否可用）。
	local b2=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
		-- 检查对方怪兽区域是否存在可成为对象的怪兽。
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 or b2 then
		-- 让玩家从可用的分支效果中选择1项（当作怪兽特殊召唤，或破坏效果）。
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),1},  --"当作怪兽特殊召唤"
			{b2,aux.Stringid(id,2),2})  --"破坏效果"
	end
	e:SetLabel(op)
	if op==1 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_SPECIAL_SUMMON)
			e:SetProperty(0)
		end
		-- 设置效果处理信息：预计特殊召唤这张卡自身。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	elseif op==2 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_DESTROY)
			e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		end
		-- 提示玩家选择要破坏的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 选择对方场上1只怪兽作为发动对象。
		local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
		-- 设置效果处理信息：预计破坏选为对象的1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
end
-- 效果处理函数：根据发动时记录的选项，执行将自身当作通常怪兽·调整特殊召唤并可选进行同调召唤，或破坏成为对象的对方怪兽。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		local c=e:GetHandler()
		-- 确认这张卡仍与当前连锁有联系且仍能以指定参数当作通常怪兽·调整特殊召唤。
		if c:IsRelateToChain() and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1e4,TYPES_NORMAL_TRAP_MONSTER+TYPE_TUNER,0,0,1,RACE_SPELLCASTER,ATTRIBUTE_DARK) then
			c:AddMonsterAttribute(TYPE_NORMAL+TYPE_TUNER)
			-- 将这张卡（已附加通常怪兽·调整属性，不当作陷阱卡使用）表侧表示特殊召唤到自己怪兽区域并判断是否成功。
			if Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)~=0 then
				-- 获取额外卡组中当前能够进行同调召唤的同调怪兽组。
				local g=Duel.GetMatchingGroup(Card.IsSynchroSummonable,tp,LOCATION_EXTRA,0,nil,nil)
				-- 若额外卡组存在可同调召唤的怪兽，询问玩家是否进行同调召唤。
				if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否同调召唤？"
					-- 中断当前效果处理，使随后的同调召唤与自身特殊召唤视为不同时处理。
					Duel.BreakEffect()
					-- 提示玩家选择要同调召唤的怪兽。
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
					local sg=g:Select(tp,1,1,nil)
					-- 用自己场上的怪兽作为素材，对所选同调怪兽进行同调召唤。
					Duel.SynchroSummon(tp,sg:GetFirst(),nil)
				end
			end
		end
	elseif e:GetLabel()==2 then
		-- 获取发动时选为对象的那只怪兽。
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
			-- 将成为对象的对方怪兽用效果破坏。
			Duel.Destroy(tc,REASON_EFFECT)
		end
	end
end
