--怨念のキラードール
-- 效果：
-- 这张卡因永续魔法的效果从场上送去墓地的场合，自己的回合的准备阶段时从墓地特殊召唤。
function c72657739.initial_effect(c)
	-- 这张卡因永续魔法的效果从场上送去墓地的场合，自己的回合的准备阶段时从墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- 【脚本缺陷 YGO344】作为负责在送去墓地时注册后续准备阶段诱发效果的登记器e1（SINGLE+CONTINUOUS EVENT_TO_GRAVE），缺少EFFECT_FLAG_CANNOT_DISABLE。若该卡在送墓时处于效果无效状态，登记器可能被跳过导致后续墓地准备阶段效果漏注册；应补充e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetOperation(c72657739.regop)
	c:RegisterEffect(e1)
end
-- 登记器处理函数：若这张卡是因永续魔法卡的效果从场上送去墓地的，则在墓地中的这张卡上注册一个下次自己回合准备阶段强制发动的特殊召唤效果
function c72657739.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT)
		and re:GetActiveType()==TYPE_CONTINUOUS+TYPE_SPELL then
		-- 自己的回合的准备阶段时从墓地特殊召唤。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(72657739,0))  --"特殊召唤"
		e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetCountLimit(1)
		e1:SetRange(LOCATION_GRAVE)
		e1:SetCondition(c72657739.spcon)
		e1:SetTarget(c72657739.sptg)
		e1:SetOperation(c72657739.spop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN)
		c:RegisterEffect(e1)
	end
end
-- 准备阶段诱发效果的发动条件：当前回合玩家必须是这张卡的控制者tp
function c72657739.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家Duel.GetTurnPlayer()是否等于tp
	return Duel.GetTurnPlayer()==tp
end
-- 准备阶段诱发效果的目标函数：此效果为必发效果，无对象选择，仅登记特殊召唤自身的OperationInfo
function c72657739.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：预计将自身（e:GetHandler()）从墓地特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 准备阶段诱发效果的处理函数：检查自己主要怪兽区是否有空位以及自身是否仍与该效果有联系，满足则从墓地表侧表示特殊召唤自身
function c72657739.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己主要怪兽区没有可用空位（<=0），则直接结束处理不进行特殊召唤
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将墓地中的这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
	end
end
