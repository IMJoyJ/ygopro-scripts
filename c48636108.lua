--U.A.マン・オブ・ザ・マッチ
-- 效果：
-- 这个卡名在规则上也当作「方程式运动员」卡使用。这个卡名的卡在1回合只能发动1张。
-- ①：自己的「超级运动员」怪兽或者「方程式运动员」怪兽去用战斗破坏对方怪兽的伤害计算后或者去给与对方战斗伤害时才能发动。从自己的手卡·墓地选「超级运动员」怪兽以及「方程式运动员」怪兽任意数量守备表示特殊召唤（同名卡最多1张）。
function c48636108.initial_effect(c)
	-- ①：自己的「超级运动员」怪兽或者「方程式运动员」怪兽去用战斗破坏对方怪兽的伤害计算后或者去给与对方战斗伤害时才能发动。从自己的手卡·墓地选「超级运动员」怪兽以及「方程式运动员」怪兽任意数量守备表示特殊召唤（同名卡最多1张）。（e1处理战斗破坏对方怪兽的伤害计算后时点，e2克隆e1处理造成战斗伤害时点；【真实缺陷】e1/e2未声明CATEGORY_GRAVE_SPSUMMON且sptg第42行错误写成LOCATION_DECK而非LOCATION_HAND+LOCATION_GRAVE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48636108,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BATTLED)
	e1:SetCountLimit(1,48636108+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c48636108.spcon)
	e1:SetTarget(c48636108.sptg)
	e1:SetOperation(c48636108.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetDescription(aux.Stringid(48636108,1))  --"特殊召唤"
	e2:SetCondition(c48636108.spcon2)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	c:RegisterEffect(e2)
end
-- 过滤条件：「超级运动员」（0xb2）或「方程式运动员」（0x107）怪兽
function c48636108.filter(c)
	return c:IsSetCard(0xb2,0x107) and c:IsType(TYPE_MONSTER)
end
-- 特殊召唤过滤条件：满足filter且可守备表示特殊召唤的怪兽
function c48636108.spfilter(c,e,tp)
	return c48636108.filter(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- e1发动条件：己方「超级运动员」或「方程式运动员」怪兽在伤害计算后战斗破坏了对方怪兽
function c48636108.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取本次战斗的被攻击怪兽
	local d=Duel.GetAttackTarget()
	if not d then return false end
	if d:IsControler(tp) then a,d=d,a end
	return c48636108.filter(a) and d:IsStatus(STATUS_BATTLE_DESTROYED)
end
-- e2发动条件：己方「超级运动员」或「方程式运动员」怪兽对对方造成了战斗伤害
function c48636108.spcon2(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	return ep~=tp and tc:IsControler(tp) and c48636108.filter(tc)
end
-- 目标检查函数：确认己方怪兽区有空位，且手卡或墓地存在至少1只可守备表示特殊召唤的指定怪兽
function c48636108.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方手卡或墓地是否存在至少1只满足spfilter条件的怪兽
		and Duel.IsExistingMatchingCard(c48636108.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 【真实缺陷】此处将操作信息位置错误写成了LOCATION_DECK，而卡文与实际处理均是从手卡·墓地特殊召唤（LOCATION_HAND+LOCATION_GRAVE）。实际影响：既漏标LOCATION_GRAVE（且e1/e2未声明CATEGORY_GRAVE_SPSUMMON），导致《屋敷童》《闭锁世界的冥神》无法连锁，又错标了LOCATION_DECK（可能误导检测卡组特殊召唤的卡）。正确思路：应补充CATEGORY_GRAVE_SPSUMMON并将此处改为LOCATION_HAND+LOCATION_GRAVE。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：在怪兽区空位和《青眼精灵龙》限制内，从手卡·墓地选任意数量卡名互不相同的「超级运动员」/「方程式运动员」怪兽守备表示特殊召唤
function c48636108.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方怪兽区域当前可用的空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取己方手卡·墓地中满足spfilter且不受《王家长眠之谷》影响的怪兽组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c48636108.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp)
	if ft<=0 or g:GetCount()==0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从候选怪兽组中选择1至ft只卡名互不相同的怪兽
	local sg=g:SelectSubGroup(tp,aux.dncheck,false,1,ft)
	-- 【真实缺陷 / YGO265】将选中的怪兽以表侧守备表示特殊召唤到己方场上。因处理包含非取对象从墓地特殊召唤，但e1/e2未声明CATEGORY_GRAVE_SPSUMMON且sptg第42行错误写成了LOCATION_DECK而非LOCATION_HAND+LOCATION_GRAVE，会导致《屋敷童》《闭锁世界的冥神》无法连锁（参见官方FAQ fid=23215）。正确思路：在e1的SetCategory中追加CATEGORY_GRAVE_SPSUMMON，并将sptg第42行的位置改为LOCATION_HAND+LOCATION_GRAVE。
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
