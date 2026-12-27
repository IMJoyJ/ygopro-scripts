--聖天樹の月桂精
-- 效果：
-- 植物族怪兽2只
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡不会被作为攻击对象（自己场上只有被这个效果适用的怪兽存在的状态中对方的攻击变成对自己的直接攻击）。
-- ②：把自己场上1只怪兽解放，以「圣天树之月桂精」以外的自己墓地2只植物族连接怪兽为对象才能发动。那些怪兽回到额外卡组。
function c7984540.initial_effect(c)
	-- 定义连接召唤条件：使用2只连接种族为植物族的怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_PLANT),2,2)
	c:EnableReviveLimit()
	-- ①：这张卡不会被作为攻击对象（自己场上只有被这个效果适用的怪兽存在的状态中对方的攻击变成对自己的直接攻击）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IGNORE_BATTLE_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把自己场上1只怪兽解放，以「圣天树之月桂精」以外的自己墓地2只植物族连接怪兽为对象才能发动。那些怪兽回到额外卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(7984540,0))
	e2:SetCategory(CATEGORY_TOEXTRA)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,7984540)
	e2:SetCost(c7984540.tdcost)
	e2:SetTarget(c7984540.tdtg)
	e2:SetOperation(c7984540.tdop)
	c:RegisterEffect(e2)
end
-- ②效果代价：检查并从自己场上解放1只怪兽。
function c7984540.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己场上是否存在至少1只可解放的怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,nil,1,nil) end
	-- 让控制者从自己场上选择1只可解放的怪兽。
	local g=Duel.SelectReleaseGroup(tp,nil,1,1,nil)
	-- 以代价原因将选择的怪兽解放。
	Duel.Release(g,REASON_COST)
end
-- 筛选函数：选出「圣天树之月桂精」（7984540）以外、可回到额外卡组的植物族连接怪兽。
function c7984540.tdfilter(c)
	return c:IsType(TYPE_LINK) and c:IsRace(RACE_PLANT) and not c:IsCode(7984540) and c:IsAbleToExtra()
end
-- ②效果对象选择与信息登记：校验自己墓地是否存在2只满足tdfilter的怪兽，选择其中2只作为对象并登记CATEGORY_TOEXTRA操作信息。
function c7984540.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：检查chkc位于墓地且满足tdfilter。【静态分析提示 YGO304】此处缺少单侧控制者限定（chkc:IsControler(tp)），与同函数仅查己方墓地的 Duel.IsExistingTarget 不完全对称；当前OCG暂无非场上墓地转对象卡，属防御性修正，补写 chkc:IsControler(tp) 更严谨。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c7984540.tdfilter(chkc) end
	-- 校验自己墓地是否存在至少2张满足tdfilter条件且可成为对象的植物族连接怪兽。
	if chk==0 then return Duel.IsExistingTarget(c7984540.tdfilter,tp,LOCATION_GRAVE,0,2,nil) end
	-- 向控制者发送“请选择要回到额外卡组的卡”的提示。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(7984540,1))  --"请选择要回到额外卡组的卡"
	-- 让控制者从自己墓地选择2只满足tdfilter条件的植物族连接怪兽作为对象。
	local g=Duel.SelectTarget(tp,c7984540.tdfilter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 登记将选中的2只对象怪兽回到额外卡组（CATEGORY_TOEXTRA）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,g:GetCount(),0,0)
end
-- ②效果结算：获取本次连锁的所有对象怪兽，筛选出仍与效果有联系的卡并全部回到额外卡组。
function c7984540.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁在target阶段指定的全部对象卡片组。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=tg:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		-- 以效果原因将仍与效果有联系的对象连接怪兽送回持有者额外卡组（对额外怪兽SEQ_DECKSHUFFLE会返回额外卡组）。
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
