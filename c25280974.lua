--魔道化リジョン
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在怪兽区域存在，自己在通常召唤外加上只有1次，自己主要阶段可以把1只魔法师族怪兽表侧攻击表示上级召唤。
-- ②：这张卡从场上送去墓地的场合才能发动。从自己的卡组·墓地选1只魔法师族通常怪兽加入手卡。
function c25280974.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，自己在通常召唤外加上只有1次，自己主要阶段可以把1只魔法师族怪兽表侧攻击表示上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25280974,1))  --"使用「魔道化 利真」的效果召唤"
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_HAND,0)
	-- 设置该追加通常召唤效果的目标过滤函数，限定仅对魔法师族怪兽生效
	e1:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_SPELLCASTER))
	e1:SetValue(0x1)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡从场上送去墓地的场合才能发动。从自己的卡组·墓地选1只魔法师族通常怪兽加入手卡。【缺陷提示：第17行误将 e2:SetDescription 写成了 e1:SetDescription，覆盖了已注册的 e1 描述且使 e2 缺失描述】
	local e2=Effect.CreateEffect(c)
	-- 设置效果描述文本（stringid 0，本意应为②效果的描述）。【静态诊断 YGO324 核实为铁板钉钉的真实脚本缺陷：复制粘贴漏改变量名，在 e1 已注册后错误调用了 e1:SetDescription 而非 e2:SetDescription。实战影响：已注册的①效果(e1)的提示描述被错误覆盖为②效果的文本，而②效果(e2)缺失自身描述】
	e1:SetDescription(aux.Stringid(25280974,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,25280974)
	e2:SetCondition(c25280974.thcon)
	e2:SetTarget(c25280974.thtg)
	e2:SetOperation(c25280974.thop)
	c:RegisterEffect(e2)
end
-- ②效果发动条件：判断这张卡送去墓地前的位置是否为场上（包括怪兽区或魔陷区）
function c25280974.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 检索/回收过滤条件：判断卡片是否为可以加入手卡的魔法师族通常怪兽
function c25280974.filter(c)
	return c:IsType(TYPE_NORMAL) and c:IsRace(RACE_SPELLCASTER) and c:IsAbleToHand()
end
-- ②效果发动检测与操作信息设置：确认自己卡组或墓地存在符合条件的魔法师族通常怪兽并声明加入手卡操作信息
function c25280974.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组和墓地中是否存在至少1只满足条件的魔法师族通常怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c25280974.filter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 设置当前连锁的操作信息为从自己卡组或墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果处理：从自己卡组或墓地选择1只魔法师族通常怪兽加入手卡并给对方确认
function c25280974.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要加入手卡的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 在受王家长眠之谷效果限制的过滤条件下，让玩家从自己卡组或墓地选择1只魔法师族通常怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c25280974.filter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
