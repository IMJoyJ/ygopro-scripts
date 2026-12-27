--アーマード・ホワイトベア
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：场上有同调怪兽存在，这张卡召唤·特殊召唤成功的场合，以自己墓地1张场地魔法卡为对象才能发动。那张卡加入手卡。
-- ②：这张卡被战斗或者对方的效果破坏送去墓地的场合才能发动。从自己的卡组·墓地选「铠装白熊」以外的1只4星以下的兽族怪兽特殊召唤。
function c17170970.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：场上有同调怪兽存在，这张卡召唤·特殊召唤成功的场合，以自己墓地1张场地魔法卡为对象才能发动。那张卡加入手卡。（注意：第25行误写了e1:SetCountLimit，导致召唤时e1的实际计数ID被覆盖成17170971，与Clone出的特殊召唤时e2用的17170970脱节）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,17170970)
	e1:SetCondition(c17170970.thcon)
	e1:SetTarget(c17170970.thtg)
	e1:SetOperation(c17170970.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被战斗或者对方的效果破坏送去墓地的场合才能发动。从自己的卡组·墓地选「铠装白熊」以外的1只4星以下的兽族怪兽特殊召唤。（注意：第25行误将e3的CountLimit写给e1，导致②效果完全失去1回合1次限制）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	-- 【严重脚本缺陷/YGO324】配置②效果e3时复制粘贴漏改变量名，误写为e1:SetCountLimit(1,17170971)：不仅把已注册的e1（召唤时①效果）的1回合1次ID从17170970覆盖为17170971（与e2特召时①效果脱节，使召唤与特召①效果同一回合可各发1次），更导致e3（②效果）完全没有1回合1次限制，可无限次发动；应改为e3:SetCountLimit(1,17170971)
	e1:SetCountLimit(1,17170971)
	e3:SetCondition(c17170970.spcon)
	e3:SetTarget(c17170970.sptg)
	e3:SetOperation(c17170970.spop)
	c:RegisterEffect(e3)
end
-- 同调怪兽过滤函数：检查卡片是否为表侧表示的同调怪兽
function c17170970.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO)
end
-- ①效果发动条件函数：检查双方怪兽区域是否存在至少1只表侧表示的同调怪兽
function c17170970.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方怪兽区域中是否存在表侧表示的同调怪兽
	return Duel.IsExistingMatchingCard(c17170970.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- 场地魔法过滤函数：检查卡片是否为可以加入手卡的场地魔法卡
function c17170970.filter(c)
	return c:IsType(TYPE_FIELD) and c:IsAbleToHand()
end
-- ①效果目标函数：检查自己墓地是否存在可成为对象的场地魔法卡，选择1张作为对象并登记回收手卡操作信息
function c17170970.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c17170970.filter(chkc) end
	-- 发动可行性检查：确认自己墓地存在至少1张可以加入手卡的场地魔法卡可成为对象
	if chk==0 then return Duel.IsExistingTarget(c17170970.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家显示提示信息“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张符合条件的场地魔法卡作为效果对象
	local g=Duel.SelectTarget(tp,c17170970.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 向系统登记将所选场地魔法卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果处理函数：若对象场地魔法卡仍与本效果相关，则将其加入持有者手卡
function c17170970.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果在发动时指定的墓地场地魔法卡对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标场地魔法卡按效果加入持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ②效果发动条件函数：检查这张卡是否因战斗破坏送去墓地，或者在自己控制下因对方效果破坏送去墓地
function c17170970.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_BATTLE)
		or (rp==1-tp and c:IsReason(REASON_DESTROY) and c:IsPreviousControler(tp))
end
-- ②效果特殊召唤过滤函数：检查卡片是否为「铠装白熊」以外、4星以下、兽族且可以被特殊召唤的怪兽
function c17170970.spfilter(c,e,tp)
	return c:IsRace(RACE_BEAST) and c:IsLevelBelow(4) and not c:IsCode(17170970) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果目标函数：检查自己怪兽区有空位且自己卡组或墓地存在可特殊召唤的符合条件怪兽，并登记特召操作信息
function c17170970.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己的卡组或墓地存在至少1只符合条件的兽族怪兽
		and Duel.IsExistingMatchingCard(c17170970.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向系统登记从自己卡组或墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ②效果处理函数：若自己怪兽区有空位，则从卡组·墓地（过滤王家长眠之谷）选1只符合条件的怪兽特殊召唤
function c17170970.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若自己怪兽区域已无空位，则不进行处理直接返回
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家显示提示信息“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己的卡组或墓地（不受王家长眠之谷影响）选择1只符合条件的兽族怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c17170970.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
