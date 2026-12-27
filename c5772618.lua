--HSRカイドレイク
-- 效果：
-- 机械族·风属性调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤成功的场合，可以从以下效果选择1个发动。
-- ●这张卡以外的场上的卡全部破坏。
-- ●对方场上的全部表侧表示的卡的效果无效。
-- ②：这张卡被对方送去墓地的场合才能发动。从卡组把1只「疾行机人」怪兽加入手卡。
function c5772618.initial_effect(c)
	-- 定义同调召唤素材：机械族·风属性调整（sfilter）＋调整以外的怪兽1只以上。
	aux.AddSynchroProcedure(c,c5772618.sfilter,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡同调召唤成功的场合，可以从以下效果选择1个发动。●这张卡以外的场上的卡全部破坏。●对方场上的全部表侧表示的卡的效果无效。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(5772618,0))  --"选择效果发动"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,5772618)
	e1:SetCondition(c5772618.con)
	e1:SetTarget(c5772618.target)
	e1:SetOperation(c5772618.operation)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡被对方送去墓地的场合才能发动。从卡组把1只「疾行机人」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(5772618,3))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,5772619)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c5772618.thcon)
	e2:SetTarget(c5772618.thtg)
	e2:SetOperation(c5772618.thop)
	c:RegisterEffect(e2)
end
-- 同调调整素材过滤函数：检查怪兽是否为机械族且风属性。
function c5772618.sfilter(c)
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_WIND)
end
-- ①效果发动条件：检查这张卡是否是以同调召唤方式特殊召唤成功。
function c5772618.con(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果目标函数：检查场上是否有其他卡可破坏或对方场上是否有可无效的表侧表示卡，让操作者从中选择1个选项发动并记录到 Label，随后动态设置对应的 Category 与操作信息。
function c5772618.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取场上除这张卡以外的所有卡，作为破坏选项的候选卡片组。
	local b1=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
	-- 获取对方场上所有可被无效化的表侧表示卡（aux.NegateAnyFilter），作为无效选项的候选卡片组。
	local b2=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	if chk==0 then return #b1>0 or #b2>0 end
	local off=1
	local ops={}
	local opval={}
	if #b1>0 then
		ops[off]=aux.Stringid(5772618,1)  --"这张卡以外的场上的卡全部破坏"
		opval[off]=0
		off=off+1
	end
	if #b2>0 then
		ops[off]=aux.Stringid(5772618,2)  --"对方场上的全部表侧表示的卡的效果无效"
		opval[off]=1
		off=off+1
	end
	-- 让操作者从当前满足发动条件的选项列表中选择1个发动。
	local op=Duel.SelectOption(tp,table.unpack(ops))+1
	local sel=opval[op]
	e:SetLabel(sel)
	-- 向对方玩家提示操作者所选择发动的具体效果选项。
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(5772618,sel+1))
	if sel==0 then
		e:SetCategory(CATEGORY_DESTROY)
		-- 选择破坏选项时，设置连锁操作信息：预计破坏候选组 b1 中的全部卡。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,b1,b1:GetCount(),0,0)
	else
		e:SetCategory(CATEGORY_DISABLE)
	end
end
-- ①效果处理函数：根据 Label 判断执行全破坏分支（破坏这张卡以外的场上全部卡），还是遍历对方场上表侧表示卡并依次施加无效化效果。
function c5772618.operation(e,tp,eg,ep,ev,re,r,rp)
	local sel=e:GetLabel()
	local c=e:GetHandler()
	-- 重新获取场上除这张卡自身外的所有卡（若这张卡已与效果失去联系则包含全场的卡，符合规则处理）。
	local b1=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	-- 重新获取对方场上所有当前可被无效化的表侧表示卡。
	local b2=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	if sel==0 then
		-- 以效果为原因破坏卡片组 b1 中的全部卡。
		Duel.Destroy(b1,REASON_EFFECT)
	else
		local nc=b2:GetFirst()
		while nc do
			-- ●对方场上的全部表侧表示的卡的效果无效（施加 EFFECT_DISABLE 使怪兽效果无效，离场或变为里侧表示时重置）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			nc:RegisterEffect(e1)
			-- ●对方场上的全部表侧表示的卡的效果无效（施加 EFFECT_DISABLE_EFFECT 使卡片已发动/适用的效果无效，离场或变为里侧表示时重置；注：第85行缺失 SetValue(RESET_TURN_SET)）。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 【真实脚本缺陷 / YGO307】单卡无效化效果 e2（EFFECT_DISABLE_EFFECT）缺少 e2:SetValue(RESET_TURN_SET)。按 ocgcore/processor.cpp:2060 逻辑，生成 EFFECT_DISABLE_CHAIN 时会执行 negeff->reset_flag = RESET_EVENT | deffect->get_value()，缺失 RESET_TURN_SET 会导致目标在变为里侧表示后该重置标志位缺失，可能无法正确重置无效状态。应补充 e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			nc:RegisterEffect(e2)
			if nc:IsType(TYPE_TRAPMONSTER) then
				-- ●对方场上的全部表侧表示的卡的效果无效（若目标为陷阱怪兽，追加 EFFECT_DISABLE_TRAPMONSTER 使陷阱怪兽状态无效）。
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD)
				nc:RegisterEffect(e3)
			end
			nc=b2:GetNext()
		end
	end
end
-- ②效果发动条件：检查这张卡是否在自己场上（控制者为 tp）被对方（rp==1-tp）送去墓地。
function c5772618.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp)
end
-- 检索过滤函数：检查卡片是否为「疾行机人」怪兽且能加入手卡。
function c5772618.thfilter(c)
	return c:IsSetCard(0x2016) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果目标函数：检查卡组中是否存在可加入手卡的「疾行机人」怪兽，并设置检索操作信息。
function c5772618.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查（chk==0）：确认自己卡组中是否存在至少1只满足 thfilter 的「疾行机人」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c5772618.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理函数：从卡组选择1只「疾行机人」怪兽加入手卡并给对方确认。
function c5772618.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向操作者发送选择提示信息：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让操作者从自己卡组选择1只满足 thfilter 的「疾行机人」怪兽。
	local g=Duel.SelectMatchingCard(tp,c5772618.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果为原因将所选怪兽加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
