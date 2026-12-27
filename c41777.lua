--ジェム・エンハンス
-- 效果：
-- 把自己场上存在的1只名字带有「宝石骑士」的怪兽解放，选择自己墓地存在的1只名字带有「宝石骑士」的怪兽发动。选择的怪兽从墓地特殊召唤。
function c41777.initial_effect(c)
	-- 把自己场上存在的1只名字带有「宝石骑士」的怪兽解放，选择自己墓地存在的1只名字带有「宝石骑士」的怪兽发动。选择的怪兽从墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_ATTACK,TIMING_ATTACK)
	e1:SetCost(c41777.cost)
	e1:SetTarget(c41777.target)
	e1:SetOperation(c41777.activate)
	c:RegisterEffect(e1)
end
-- 发动代价函数：检查并解放自己场上1只「宝石骑士」怪兽作为发动代价，同时设置 Label=1 供 target 区分检测路径
function c41777.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	-- 检查自己场上是否存在至少1只可解放的「宝石骑士」怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,nil,0x1047) end
	-- 向玩家发送选择要解放的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 从自己场上选择1只可解放的「宝石骑士」怪兽
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,nil,0x1047)
	-- 将所选怪兽作为代价解放（REASON_COST）
	Duel.Release(g,REASON_COST)
end
-- 墓地特召过滤函数：筛选可被当前效果通常特殊召唤的「宝石骑士」怪兽
function c41777.filter(c,e,tp)
	return c:IsSetCard(0x1047) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 目标选择与检查函数：处理对象转移校验、区分是否刚通过 cost 检查空位，并从自己墓地选择1只「宝石骑士」怪兽
function c41777.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c41777.filter(chkc,e,tp) end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 【脚本缺陷/YGO355】Cost 可能解放额外怪兽区（EMZ）的「宝石骑士」怪兽，但从墓地特召只能进入主要怪兽区（MMZ）；此处使用 Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 会误计 EMZ 解放腾出空位，当主要怪兽区已满且仅 EMZ 有「宝石骑士」怪兽时仍可发动导致空发，应改用 Duel.GetMZoneCount 检查实际可用的主要怪兽区空位
			return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
				-- 检查自己墓地是否存在至少1只可特殊召唤的「宝石骑士」怪兽
				and Duel.IsExistingTarget(c41777.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		else
			-- 非 cost 路径下检查自己怪兽区域是否有至少1个可用空位（大于0）
			return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 检查自己墓地是否存在至少1只可特殊召唤的「宝石骑士」怪兽
				and Duel.IsExistingTarget(c41777.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		end
	end
	-- 向玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足条件的「宝石骑士」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c41777.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记效果操作信息：预计从墓地特殊召唤所选的1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	e:SetLabel(0)
end
-- 效果处理函数：检查怪兽区空位后，若对象仍与效果关联则从墓地将其特殊召唤到自己场上
function c41777.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域当前是否已无可用空位，若无则结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取当前连锁的第一个对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将目标「宝石骑士」怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
