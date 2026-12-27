--デストーイ・マーチ
-- 效果：
-- ①：自己场上的「魔玩具」怪兽为对象的怪兽的效果·魔法·陷阱卡由对方发动时才能发动。那个发动无效并破坏。那之后，以下效果可以适用。
-- ●成为对象的1只「魔玩具」怪兽送去墓地，把1只8星以上的「魔玩具」融合怪兽当作融合召唤从额外卡组特殊召唤。这个效果特殊召唤的怪兽在下次的自己结束阶段除外。
function c74416026.initial_effect(c)
	-- ①：自己场上的「魔玩具」怪兽为对象的怪兽的效果·魔法·陷阱卡由对方发动时才能发动。那个发动无效并破坏。那之后，以下效果可以适用。●成为对象的1只「魔玩具」怪兽送去墓地，把1只8星以上的「魔玩具」融合怪兽当作融合召唤从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c74416026.condition)
	e1:SetTarget(c74416026.target)
	e1:SetOperation(c74416026.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选控制者为tp、位于主要怪兽区或额外怪兽区且属于「魔玩具」字段的卡
function c74416026.filter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsSetCard(0xad)
end
-- ①效果发动条件：对方发动了取自己场上「魔玩具」怪兽为对象的怪兽效果或魔法·陷阱卡的发动，且该连锁发动可以被无效
function c74416026.condition(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取连锁ev所指定的对象卡片组
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return g and g:IsExists(c74416026.filter,1,nil,tp)
		-- 判定连锁ev的发动可被无效，且属于怪兽效果或魔法·陷阱卡的发动（EFFECT_TYPE_ACTIVATE）
		and Duel.IsChainNegatable(ev) and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE))
end
-- ①效果的对象/信息函数：始终可发动，并设置无效发动与（若可破坏且有联系）破坏的操作信息
function c74416026.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁无效eg发动的操作信息（CATEGORY_NEGATE）
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置本次连锁破坏eg的操作信息（CATEGORY_DESTROY）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 过滤函数：筛选可送去墓地且送墓后额外卡组存在可当作融合召唤特殊召唤的8星以上「魔玩具」融合怪兽的卡
function c74416026.tgfilter(c,e,tp)
	-- 判断c能否送去墓地，且额外卡组有能通过spfilter的对应融合怪兽
	return c:IsAbleToGrave() and Duel.IsExistingMatchingCard(c74416026.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
-- 过滤函数：筛选8星以上的「魔玩具」融合怪兽，且满足融合召唤特殊召唤条件与额外卡组格子限制
function c74416026.spfilter(c,e,tp,tc)
	return c:IsType(TYPE_FUSION) and c:IsLevelAbove(8) and c:IsSetCard(0xad)
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		-- 检查该融合怪兽能否满足融合素材相关规则，并检查将其特殊召唤时额外卡组可用格子是否大于0（假设tc离场）
		and c:CheckFusionMaterial() and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0
end
-- ①效果处理函数：无效并破坏对方卡的发动，之后可任选将1只成为对象的「魔玩具」怪兽送墓并把1只8星以上「魔玩具」融合怪兽当作融合召唤从额外卡组特殊召唤，最后注册下次自己结束阶段除外的延迟效果
function c74416026.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方连锁的对象卡片组并过滤出其中自己场上的「魔玩具」怪兽
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS):Filter(c74416026.filter,nil,tp)
	-- 无效对方连锁的发动，若对方的卡仍与该效果有联系且将其破坏成功，则继续后续处理
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)~=0 then
		local tg=g:Filter(Card.IsRelateToEffect,nil,re)
		-- 检查仍与对方效果有联系的对象怪兽中是否有满足tgfilter的卡，且满足必须作为融合素材的规则限制
		if tg:IsExists(c74416026.tgfilter,1,nil,e,tp) and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL)
			-- 询问玩家是否适用后续特殊召唤融合怪兽的效果
			and Duel.SelectYesNo(tp,aux.Stringid(74416026,0)) then  --"是否特殊召喚？"
			-- 中断当前效果处理（使前后的破坏与送墓·特殊召唤视为不同时处理）
			Duel.BreakEffect()
			-- 提示自己玩家选择要送去墓地的「魔玩具」怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			local tc=tg:FilterSelect(tp,c74416026.tgfilter,1,1,nil,e,tp):GetFirst()
			-- 将选中的「魔玩具」怪兽以效果送去墓地，若未送入墓地则结束后续处理【静态诊断YGO402真实缺陷：e1同一可选分支已设置CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON，但漏写了该分支执行的CATEGORY_TOGRAVE（且target未设对应送墓信息），导致依赖GetCategory检测送墓效果的卡片或AI无法识别本卡可能送墓，应在e1的SetCategory中补上CATEGORY_TOGRAVE】
			if Duel.SendtoGrave(tc,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
			-- 提示自己玩家选择要特殊召唤的融合怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 从额外卡组选择1只8星以上的「魔玩具」融合怪兽
			local sc=Duel.SelectMatchingCard(tp,c74416026.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil):GetFirst()
			sc:SetMaterial(nil)
			-- 以融合召唤方式开始特殊召唤该怪兽（与SpecialSummonComplete配对使用）
			if Duel.SpecialSummonStep(sc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP) then
				local c=e:GetHandler()
				local fid=c:GetFieldID()
				-- 这个效果特殊召唤的怪兽在下次的自己结束阶段除外。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				e1:SetCode(EVENT_PHASE+PHASE_END)
				e1:SetCountLimit(1)
				e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
				e1:SetLabelObject(sc)
				e1:SetCondition(c74416026.rmcon)
				e1:SetOperation(c74416026.rmop)
				-- 判断是否正处于自己的结束阶段（如果是，则需等到再下一次自己结束阶段才除外）
				if Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_END then
					-- 将当前回合数与字段ID记录到Label中，以便rmcon跳过本回合结束阶段并在下次自己结束阶段触发
					e1:SetLabel(Duel.GetTurnCount(),fid)
					e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN,2)
					sc:RegisterFlagEffect(74416026,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,2,fid)
				else
					e1:SetLabel(0,fid)
					e1:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN)
					sc:RegisterFlagEffect(74416026,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,1,fid)
				end
				-- 将负责在下次自己结束阶段除外该融合怪兽的延迟效果注册给玩家tp
				Duel.RegisterEffect(e1,tp)
				-- 完成本次特殊召唤流程并触发相关召唤成功时点
				Duel.SpecialSummonComplete()
				sc:CompleteProcedure()
			end
		end
	end
end
-- 延迟除外效果的条件函数：在自己结束阶段、非记录的当回合且怪兽仍带有对应fid标记时成立
function c74416026.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local turn,fid=e:GetLabel()
	-- 检查当前是否为自己回合、回合数不等于记录的回合数且目标怪兽仍带有对应的FieldID标记
	return Duel.GetTurnPlayer()==tp and Duel.GetTurnCount()~=turn and tc:GetFlagEffectLabel(74416026)==fid
end
-- 延迟除外效果的处理函数：将记录的融合怪兽表侧除外
function c74416026.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将该融合怪兽以效果表侧表示除外
	Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
end
