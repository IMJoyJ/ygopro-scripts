--サイ・ガール
-- 效果：
-- 从游戏中除外的这张卡特殊召唤成功时，把自己卡组最上面的卡里侧表示从游戏中除外。这张卡从场上送去墓地时，这张卡的效果除外的自己的卡加入手卡。
function c99070951.initial_effect(c)
	-- 从游戏中除外的这张卡特殊召唤成功时，把自己卡组最上面的卡里侧表示从游戏中除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(99070951,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c99070951.rmcon)
	e1:SetTarget(c99070951.rmtg)
	e1:SetOperation(c99070951.rmop)
	c:RegisterEffect(e1)
	-- 这张卡从场上送去墓地时，这张卡的效果除外的自己的卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(99070951,1))  --"加入手牌"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c99070951.thcon)
	e2:SetTarget(c99070951.thtg)
	e2:SetOperation(c99070951.thop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件检查：确认本卡特殊召唤前的位置是除外区（LOCATION_REMOVED）
function c99070951.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_REMOVED)
end
-- ①效果的目标判定函数：必发效果直接返回true，并声明将从自己卡组除外1张卡
function c99070951.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明当前连锁将从自己卡组除外1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：取得卡组最上方的1张卡并里侧除外，随后给双方卡注册标识并记录引用
function c99070951.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己卡组最上方的1张卡组成卡片组g
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	-- [轻微缺陷/规范不一致/YGO319] 检查卡组顶卡是否存在及是否可被除外；但此处调用 `tc:IsAbleToRemove()` 未传入 `POS_FACEDOWN`（ocgcore 默认按 `POS_FACEUP` 校验，仅影响衍生物里侧除外限制等边界）。虽然卡组正常不存在衍生物、常规对局无实际差异，但严格应写 `tc:IsAbleToRemove(tp,POS_FACEDOWN)` 以与第38行的里侧除外操作完全匹配。
	if not tc or not tc:IsAbleToRemove() then return end
	-- 禁用紧接着一次卡组操作后的自动洗牌检测，避免除外卡组顶卡后洗切卡组
	Duel.DisableShuffleCheck()
	-- 将取得的卡组最上方的卡以里侧表示作为效果除外
	Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)
	tc:RegisterFlagEffect(99070951,RESET_EVENT+RESETS_STANDARD,0,1)
	if c:IsLocation(LOCATION_MZONE) then
		c:RegisterFlagEffect(99070951,RESET_EVENT+0x680000,0,1)
	end
	e:SetLabelObject(tc)
end
-- ②效果的发动条件检查：确认本卡是从场上送去墓地，且本卡与此前由①效果除外的那张卡都仍持有配对标识（仍在原状态未重置）
function c99070951.thcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject():GetLabelObject()
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) and e:GetHandler():GetFlagEffect(99070951)~=0
		and tc and tc:GetFlagEffect(99070951)~=0
end
-- ②效果的目标判定函数：必发效果直接返回true，取出①效果记录的卡并声明加入手卡的操作信息
function c99070951.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local tc=e:GetLabelObject():GetLabelObject()
	-- 声明当前连锁将把此前由①效果除外的那张卡tc加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,tc,1,0,0)
end
-- ②效果的处理函数：确认记录的卡tc仍持有标识后将其加入手卡
function c99070951.thop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject():GetLabelObject()
	if tc and tc:GetFlagEffect(99070951)~=0 then
		-- 将此前由①效果除外的那张卡tc以效果加入持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
