--スペースタイムポリス
-- 效果：
-- 这张卡特殊召唤成功时，选择对方场上表侧表示存在的1张卡从游戏中除外。这张卡从场上离开时，这张卡的效果从游戏中除外的卡在对方场上盖放。
function c47126872.initial_effect(c)
	-- 这张卡特殊召唤成功时，选择对方场上表侧表示存在的1张卡从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47126872,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c47126872.rmtg)
	e1:SetOperation(c47126872.rmop)
	c:RegisterEffect(e1)
	-- 这张卡从场上离开时，这张卡的效果从游戏中除外的卡在对方场上盖放。（【真缺陷/YGO382】e2处理非怪兽卡的Duel.SSet未校验IsSSetable()/IsForbidden()，见id=18说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47126872,1))  --"盖放"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCondition(c47126872.setcon)
	e2:SetTarget(c47126872.settg)
	e2:SetOperation(c47126872.setop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
end
-- 除外目标过滤函数：判定卡片是否为表侧表示且能够被除外
function c47126872.filter(c)
	return c:IsFaceup() and c:IsAbleToRemove()
end
-- ①效果的目标选择函数：校验对方场上表侧表示可除外卡作为对象，并登记除外操作信息（因是必发效果chk==0恒返回true）
function c47126872.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and c47126872.filter(chkc) end
	if chk==0 then return true end
	e:SetLabelObject(nil)
	-- 向玩家发送选择提示，提示选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从对方场上选择1张表侧表示且可除外的卡作为对象
	local g=Duel.SelectTarget(tp,c47126872.filter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 登记连锁操作信息：预计除外所选对象卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：将对象卡表侧除外；若除外成功且非衍生物、且这张卡仍与效果保持联系，则记录该卡并给予标识效果以便离场时追踪
function c47126872.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的除外对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 执行表侧除外并确认除外成功、对象不是衍生物，且发动此效果的这张卡仍在场上与效果保持联系
		if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and not tc:IsType(TYPE_TOKEN) and e:GetHandler():IsRelateToEffect(e) then
			e:SetLabelObject(tc)
			tc:RegisterFlagEffect(47126872,RESET_EVENT+RESETS_STANDARD,0,1)
		end
	end
end
-- ②效果的发动条件：从关联的e1取出被除外的卡，判定其仍带有本卡注册的47126872标识效果（即仍在除外区未移动）
function c47126872.setcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject():GetLabelObject()
	return tc and tc:GetFlagEffect(47126872)~=0
end
-- ②效果的目标设定函数：将记录的除外卡设为广义对象，并根据其是否为怪兽卡动态切换Category及特殊召唤操作信息
function c47126872.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local tc=e:GetLabelObject():GetLabelObject()
	-- 将e1记录的那张被除外的卡设为当前连锁的对象
	Duel.SetTargetCard(tc)
	if tc:IsType(TYPE_MONSTER) then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
		-- 若目标为怪兽卡，登记连锁操作信息：预计将其特殊召唤
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
	else
		e:SetCategory(CATEGORY_SSET)
	end
end
-- ②效果的处理函数：若目标卡仍与效果保持联系，怪兽卡则里侧守备表示特殊召唤到对方场上，魔陷卡则直接盖放到对方场上（【真缺陷/YGO382】非怪兽分支缺少可盖放/禁止令检查，见id=18说明）
function c47126872.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取e2锁定的那张被除外的卡
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	if tc:IsType(TYPE_MONSTER) then
		-- 若目标是怪兽卡，将其以里侧守备表示特殊召唤到对方场上
		Duel.SpecialSummon(tc,0,tp,1-tp,false,false,POS_FACEDOWN_DEFENSE)
	else
		-- 若目标是非怪兽卡，调用Duel.SSet将其盖放到对方场上（【真缺陷/YGO382】脚本全程未检查tc:IsSSetable()或tc:IsForbidden()；由于ocgcore的field::sset_g不检查STATUS_FORBIDDEN，被禁止令等宣言的卡会被非法盖放上场，且对方魔陷区/场地无可用位置时也缺乏前置校验。应在Duel.SSet前增加tc:IsSSetable()或not tc:IsForbidden()判定。）
		Duel.SSet(tp,tc,1-tp)
	end
end
