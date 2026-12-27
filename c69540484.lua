--クシャトリラ・バース
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己在7星怪兽召唤的场合需要的解放可以不用。
-- ②：自己主要阶段才能发动。从自己墓地的怪兽以及除外的自己怪兽之中选超量怪兽以外的1只「俱舍怒威族」怪兽特殊召唤。
-- ③：对方把魔法卡的效果发动的场合，若自己场上有「俱舍怒威族」怪兽存在，以对方墓地3张卡为对象才能发动。那些卡里侧表示除外。
function c69540484.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己在7星怪兽召唤的场合需要的解放可以不用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69540484,0))  --"使用「俱舍怒威族的停泊地」的效果召唤"
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SUMMON_PROC)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_HAND,0)
	e2:SetCountLimit(1,69540484)
	e2:SetCondition(c69540484.ntcon)
	e2:SetTarget(c69540484.nttg)
	c:RegisterEffect(e2)
	-- ②：自己主要阶段才能发动。从自己墓地的怪兽以及除外的自己怪兽之中选超量怪兽以外的1只「俱舍怒威族」怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(69540484,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,69540485)
	e3:SetTarget(c69540484.sptg)
	e3:SetOperation(c69540484.spop)
	c:RegisterEffect(e3)
	-- ③：对方把魔法卡的效果发动的场合，若自己场上有「俱舍怒威族」怪兽存在，以对方墓地3张卡为对象才能发动。那些卡里侧表示除外。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(69540484,2))  --"对方墓地3张卡除外"
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,69540486)
	e4:SetCondition(c69540484.rmcon)
	e4:SetTarget(c69540484.rmtg)
	e4:SetOperation(c69540484.rmop)
	c:RegisterEffect(e4)
end
-- 效果①的免解放召唤手续条件：存在可用怪兽区空位且无需最少解放数（minc==0）时成立
function c69540484.ntcon(e,c,minc)
	if c==nil then return true end
	-- 判定无需解放即可召唤（minc==0）且自己怪兽区至少有1个空位
	return minc==0 and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- 效果①的适用范围过滤：仅限7星怪兽
function c69540484.nttg(e,c)
	return c:IsLevel(7)
end
-- 过滤可特殊召唤的卡：「俱舍怒威族」（0x189）且非超量怪兽，位于墓地或表侧除外区，并能以当前效果正常特殊召唤
function c69540484.spfilter(c,e,tp)
	return c:IsSetCard(0x189) and not c:IsType(TYPE_XYZ) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数：检查自己怪兽区有空位且墓地或除外区存在可特殊召唤的符合条件怪兽
function c69540484.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地和除外区中是否存在至少1只满足 spfilter 条件的怪兽
		and Duel.IsExistingMatchingCard(c69540484.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 登记连锁操作信息：预计从自己墓地或除外区特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- 效果②的结算函数：检查空位后从自己墓地或除外区选择1只满足条件（且不受王家长眠之谷限制）的怪兽表侧表示特殊召唤
function c69540484.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次确认自己怪兽区仍有空位，否则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己提示“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在墓地或除外区中选择1只符合 spfilter 并通过王家长眠之谷校验的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c69540484.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤自己场上的表侧表示「俱舍怒威族」（0x189）怪兽
function c69540484.rmcfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x189)
end
-- 效果③的发动条件：对方玩家（rp==1-tp）发动了魔法卡的效果
function c69540484.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsActiveType(TYPE_SPELL)
end
-- 效果③的目标函数：检查对方墓地存在至少3张可里侧除外的卡且自己场上有表侧「俱舍怒威族」怪兽，并取3张对方墓地卡为对象
function c69540484.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性一致性缺陷 YGO304】对象转移校验 `if chkc then` 仅检查了 `chkc:IsLocation(LOCATION_GRAVE)` 与 `chkc:IsAbleToRemove(tp,POS_FACEDOWN)`，缺少 `chkc:IsControler(1-tp)`，与同函数单侧 `Duel.IsExistingTarget(...,tp,0,LOCATION_GRAVE,...)` 及卡文“对方墓地”不一致。虽因当前 OCG 暂无可将对象转移至墓地的卡而在实战中难以触发，但属防御性遗漏；建议补上 `and chkc:IsControler(1-tp)`。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsAbleToRemove(tp,POS_FACEDOWN) end
	-- 检查对方墓地是否存在至少3张能被自己里侧表示除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,3,nil,tp,POS_FACEDOWN)
		-- 检查自己怪兽区是否存在至少1只表侧表示的「俱舍怒威族」怪兽
		and Duel.IsExistingMatchingCard(c69540484.rmcfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己提示“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己在对方墓地精确选择3张可里侧表示除外的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,3,3,nil,tp,POS_FACEDOWN)
	-- 登记连锁操作信息：预计除外所选的对方墓地对象卡 g
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
-- 效果③的结算函数：筛选仍与本效果有联系的对象卡并以里侧表示除外
function c69540484.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁对象卡组中过滤出结算时仍与本效果保持联系（未离墓）的卡
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if #tg>0 then
		-- 以效果原因将仍保持联系的对象卡里侧表示除外
		Duel.Remove(tg,POS_FACEDOWN,REASON_EFFECT)
	end
end
