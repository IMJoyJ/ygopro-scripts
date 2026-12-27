--ヴォルカニック・カウンター
-- 效果：
-- 自己受到战斗伤害时，墓地存在的这张卡从游戏中除外。那个时候，自己墓地有「火山反击兽」以外的炎属性怪兽存在的场合，给与对方基本分和自己受到的战斗伤害相同的伤害。
function c66436257.initial_effect(c)
	-- 自己受到战斗伤害时，墓地存在的这张卡从游戏中除外。那个时候，自己墓地有「火山反击兽」以外的炎属性怪兽存在的场合，给与对方基本分和自己受到的战斗伤害相同的伤害。（注意：真实缺陷 YGO402，e1:SetCategory 漏写 CATEGORY_DAMAGE，影响按效果分类检测伤害效果的逻辑及 AI 判断，应改为 CATEGORY_REMOVE+CATEGORY_DAMAGE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(66436257,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetCondition(c66436257.condition)
	e1:SetTarget(c66436257.target)
	e1:SetOperation(c66436257.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：判断本次战斗伤害事件中受到伤害的玩家 ep 是否为效果发动方 tp
function c66436257.condition(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp
end
-- 发动与处理准备函数：必发效果 chk==0 直接返回 true，并在发动时登记除外自身的操作信息
function c66436257.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：预计从 tp 的墓地将这张卡本身除外 1 张
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
-- 过滤函数：检查卡片是否为炎属性且卡名不是「火山反击兽」（66436257）
function c66436257.filter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and not c:IsCode(66436257)
end
-- 效果处理函数：将墓地的这张卡除外，若成功且墓地仍有其他炎属性怪兽，则给与对方等额的效果伤害
function c66436257.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 将墓地的这张卡以表侧表示按效果除外，并判断是否成功除外（返回非 0）
	if Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)~=0
		-- 进一步检查自己墓地是否存在至少 1 张「火山反击兽」以外的炎属性怪兽
		and Duel.IsExistingMatchingCard(c66436257.filter,tp,LOCATION_GRAVE,0,1,nil) then
		-- 给与对方（1-tp）与自己所受战斗伤害（ev）数值相同的效果伤害。【真实脚本缺陷 YGO402】效果 e1 的 SetCategory 仅设置了 CATEGORY_REMOVE，未包含 CATEGORY_DAMAGE；虽因处理时才判定墓地是否存在其他炎属性怪兽而不确定是否造成伤害，但 SetCategory 仍应补上 CATEGORY_DAMAGE，以免依赖分类检测的效果/AI 漏判此效果含伤害属性。
		Duel.Damage(1-tp,ev,REASON_EFFECT)
	end
end
