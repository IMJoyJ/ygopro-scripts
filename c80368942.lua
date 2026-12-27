--コクーン・パーティ
-- 效果：
-- 自己墓地存在的名字带有「新空间侠」的怪兽每有1种类，把1只名字带有「茧状体」的怪兽从自己卡组特殊召唤。
function c80368942.initial_effect(c)
	-- 自己墓地存在的名字带有「新空间侠」的怪兽每有1种类，把1只名字带有「茧状体」的怪兽从自己卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c80368942.target)
	e1:SetOperation(c80368942.activate)
	c:RegisterEffect(e1)
end
-- 墓地计数过滤函数：筛选「新空间侠」怪兽
function c80368942.gfilter(c)
	return c:IsSetCard(0x1f) and c:IsType(TYPE_MONSTER)
end
-- 特召过滤函数：筛选卡组中可被本效果特殊召唤的「茧状体」怪兽
function c80368942.spfilter(c,e,tp)
	return c:IsSetCard(0x1e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动检查与操作信息登记：统计墓地「新空间侠」怪兽种类数，检查怪兽区空位和卡组可特召数量足够（缺陷：ct>1 时未检查青眼精灵龙效果 59822133）
function c80368942.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己墓地中所有「新空间侠」怪兽
		local g=Duel.GetMatchingGroup(c80368942.gfilter,tp,LOCATION_GRAVE,0,nil)
		local ct=c80368942.count_unique_code(g)
		e:SetLabel(ct)
		-- 检查墓地至少有1种「新空间侠」怪兽且自己怪兽区至少有对应数量的空位
		return ct>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>=ct
			-- 检查卡组中是否存在至少 ct 只可特殊召唤的「茧状体」怪兽
			and Duel.IsExistingMatchingCard(c80368942.spfilter,tp,LOCATION_DECK,0,ct,nil,e,tp)
	end
	-- 登记操作信息：预计从自己卡组特殊召唤 ct 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,e:GetLabel(),tp,LOCATION_DECK)
end
-- 效果处理：重新统计墓地「新空间侠」种类数，从卡组选择对应数量的「茧状体」怪兽同时特殊召唤
function c80368942.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取自己墓地中所有「新空间侠」怪兽
	local g=Duel.GetMatchingGroup(c80368942.gfilter,tp,LOCATION_GRAVE,0,nil)
	local ct=c80368942.count_unique_code(g)
	-- 提前返回检查（真实逻辑缺陷）：此处误将 or 写成 and，导致 ct==0 时因空位不会小于0而不返回、ct>0 且空位不足时因 ct~=0 也不返回，该保护条件实际几乎失效；应改为 if ct==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<ct then return end
	if ct==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)<ct then return end
	-- 获取自己卡组中所有满足 spfilter 条件的「茧状体」怪兽
	local sg=Duel.GetMatchingGroup(c80368942.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
	if sg:GetCount()<ct then return end
	-- 提示自己玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local spg=sg:Select(tp,ct,ct,nil)
	-- 将选中的「茧状体」怪兽以表侧表示同时特殊召唤到自己场上（真实缺陷 YGO383：当 ct>=2 时本效果强制同一玩家同时特殊召唤2只以上怪兽，但 target 与 activate 均未检查青眼精灵龙效果 Duel.IsPlayerAffectedByEffect(tp,59822133)，违反官方 FAQ fid=18176/24150；应在 ct>1 时判定并禁止发动/处理）
	Duel.SpecialSummon(spg,0,tp,tp,false,false,POS_FACEUP)
end
-- 统计卡片组中不同卡名（卡号）种类的辅助函数
function c80368942.count_unique_code(g)
	local check={}
	local count=0
	local tc=g:GetFirst()
	while tc do
		for i,code in ipairs({tc:GetCode()}) do
			if not check[code] then
				check[code]=true
				count=count+1
			end
		end
		tc=g:GetNext()
	end
	return count
end
