--不知火流 燕の太刀
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把自己场上1只不死族怪兽解放，以场上2张卡为对象才能发动。那些卡破坏。那之后，从卡组把1只「不知火」怪兽除外。
function c4333086.initial_effect(c)
	-- ①：把自己场上1只不死族怪兽解放，以场上2张卡为对象才能发动。那些卡破坏。那之后，从卡组把1只「不知火」怪兽除外。（含「这个卡名的卡在1回合只能发动1张」的誓约限制；【脚本缺陷】e1:SetCategory仅写了CATEGORY_DESTROY，漏掉了CATEGORY_REMOVE）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,4333086+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c4333086.cost)
	e1:SetTarget(c4333086.target)
	e1:SetOperation(c4333086.activate)
	c:RegisterEffect(e1)
end
-- 过滤卡组中可被除外的「不知火」（0xd9）怪兽
function c4333086.filter(c)
	return c:IsSetCard(0xd9) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 发动代价占位函数：在e的Label中标记1，表示需要执行解放代价流程，返回true
function c4333086.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- 过滤可被破坏的目标卡：排除装备在即将被解放的怪兽tc上的卡以及自身ec（避免解放后装备卡已自然破坏而成为非法对象）
function c4333086.desfilter(c,tc,ec)
	return c:GetEquipTarget()~=tc and c~=ec
end
-- 过滤作为发动代价的不死族怪兽：解放该怪兽后场上仍存在至少2张可作为破坏对象的其他卡
function c4333086.costfilter(c,ec,tp)
	if not c:IsRace(RACE_ZOMBIE) then return false end
	-- 检查除被解放怪兽c之外的全场是否存在至少2张满足desfilter且可成为效果对象的卡
	return Duel.IsExistingTarget(c4333086.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,c,c,ec)
end
-- 效果发动目标与代价处理函数：chk==0时检查是否可解放不死族怪兽且卡组存在可除外的「不知火」怪兽；正式发动时先解放代价怪兽，再选择场上2张卡为对象并设置破坏与除外操作信息
function c4333086.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsOnField() and chkc~=c end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 检查自己场上是否存在至少1只满足costfilter的可解放不死族怪兽
			return Duel.CheckReleaseGroup(tp,c4333086.costfilter,1,c,c,tp)
				-- 检查自己卡组是否存在至少1只满足filter的可除外「不知火」怪兽
				and Duel.IsExistingMatchingCard(c4333086.filter,tp,LOCATION_DECK,0,1,nil)
		else
			-- 未走cost分支时检查场上（除自身外）是否存在至少2张可成为效果对象的卡
			return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,c)
				-- 未走cost分支时检查自己卡组是否存在至少1只满足filter的可除外「不知火」怪兽
				and Duel.IsExistingMatchingCard(c4333086.filter,tp,LOCATION_DECK,0,1,nil)
		end
	end
	if e:GetLabel()==1 then
		e:SetLabel(0)
		-- 让玩家tp从自己场上选择1只满足costfilter的可解放不死族怪兽（排除自身）
		local sg=Duel.SelectReleaseGroup(tp,c4333086.costfilter,1,1,c,c,tp)
		-- 以代价原因（REASON_COST）将选择的怪兽解放
		Duel.Release(sg,REASON_COST)
	end
	-- 提示玩家tp选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家tp在场上（排除自身）选择2张卡作为破坏对象
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,2,c)
	-- 设置当前连锁的破坏操作信息，目标为所选的2张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
	-- 设置当前连锁的除外操作信息：从tp卡组除外1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：获取仍与效果有联系的目标卡并破坏，若实际破坏了至少1张卡，则从卡组选择1只「不知火」怪兽除外
function c4333086.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡，并筛选出仍与效果e保持联系的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 以效果原因破坏这些卡，并检查实际破坏数量是否不为0
	if Duel.Destroy(g,REASON_EFFECT)~=0 then
		-- 提示玩家tp选择要除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家tp从自己卡组选择1只满足filter的可除外「不知火」怪兽
		local rg=Duel.SelectMatchingCard(tp,c4333086.filter,tp,LOCATION_DECK,0,1,1,nil)
		if rg:GetCount()>0 then
			-- 中断效果处理，使破坏与除外视为不同时处理
			Duel.BreakEffect()
			-- 以效果原因将选中的「不知火」怪兽表侧表示除外。【真实脚本缺陷 YGO402】e1:SetCategory仅设置了CATEGORY_DESTROY，未包含CATEGORY_REMOVE；尽管target中已检查卡组可除外目标并调用SetOperationInfo(0,CATEGORY_REMOVE,...)，且此卡必然尝试从卡组除外，漏写会导致依赖SetCategory检测除外分类的效果无法正确识别。正确思路：将e1:SetCategory改为CATEGORY_DESTROY+CATEGORY_REMOVE。
			Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
