--マジックカード「クロス・ソウル」
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：进行1只怪兽的上级召唤。那个时候，也能作为自己场上的怪兽的代替而把对方场上的怪兽解放。这个效果上级召唤的怪兽在这个回合不能解放。
-- ②：这张卡从场上送去墓地的场合发动。对方可以让这张卡的①的效果适用。
local s,id,o=GetID()
-- 初始化卡片效果：注册①发动时进行可解放对方怪兽的上级召唤效果（e1），以及②从场上送去墓地时让对方可适用①效果的必发诱发效果（e2）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：进行1只怪兽的上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
	-- ②：这张卡从场上送去墓地的场合发动。对方可以让这张卡的①的效果适用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(s.sumcon2)
	e2:SetTarget(s.sumtg2)
	e2:SetOperation(s.sumop2)
	c:RegisterEffect(e2)
end
-- 辅助筛选函数：临时给手卡怪兽 c 赋予可将对方场上怪兽作为上级召唤祭品的单卡效果，判断其是否可以执行上级召唤或里侧上级盖放，随后立即重置临时效果并返回结果。
function s.sumfilter(c,ec)
	-- 也能作为自己场上的怪兽的代替而把对方场上的怪兽解放。（临时测试用 EFFECT_ADD_EXTRA_TRIBUTE）
	local e1=Effect.CreateEffect(ec)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
	-- 【诊断YGO302核实：写法不规范但无实战故障】经查 ocgcore/effect.cpp，EFFECT_TYPE_SINGLE 仅在设置了 EFFECT_FLAG_SINGLE_RANGE 时才会检查 SetRange 的范围限制，故此处 SetRange(LOCATION_HAND) 实际不会生效。不过该效果仅在 s.sumfilter 判定手卡怪兽期间短暂挂上并在第37行立刻 e1:Reset()，不会产生错误影响；若要严格规范可补上 EFFECT_FLAG_SINGLE_RANGE 或移除无效的 SetRange。
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetValue(POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
	c:RegisterEffect(e1)
	local res=c:IsSummonable(true,nil,1) or c:IsMSetable(true,nil,1)
	e1:Reset()
	return res
end
-- 发动可行性检查与操作信息登记：确认自己手卡存在可借由本效果进行上级召唤的怪兽。
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己手卡中是否存在满足 sumfilter 条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil,e:GetHandler()) end
	-- 设置本次连锁的操作信息：预计进行1只怪兽的通常召唤（CATEGORY_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- 效果处理：让自己从手卡选择1只满足条件的怪兽并调用 s.summon 执行上级召唤或里侧盖放。
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己发送选择要召唤的卡的提示信息（HINTMSG_SUMMON）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
	-- 让自己从手卡选择1只可通过本效果上级召唤的怪兽。
	local tc=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil,c):GetFirst()
	if tc then s.summon(e,tp,tc) end
end
-- 核心执行函数：给选中怪兽 tc 赋予可把对方怪兽作为祭品的额外祭品效果，询问表示形式后以至少1个祭品执行上级召唤或里侧上级盖放，并为其施加本回合不能被解放的限制效果（e2/e3）。
function s.summon(e,tp,tc)
	local c=e:GetHandler()
	-- 那个时候，也能作为自己场上的怪兽的代替而把对方场上的怪兽解放。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
	-- 【诊断YGO302核实：写法不规范但无实战故障】同第32行，ocgcore/effect.cpp 仅在设置 EFFECT_FLAG_SINGLE_RANGE 时检查单卡效果的 SetRange，因此此行 SetRange(LOCATION_HAND) 实际未生效。由于该效果附带 RESET_EVENT+RESETS_STANDARD，怪兽从手卡召唤或盖放上场即自动重置，实战中不会遗留到场上产生 bug；如需规范可补上 EFFECT_FLAG_SINGLE_RANGE。
	e1:SetRange(LOCATION_HAND)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetValue(POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	local s1=tc:IsSummonable(true,nil,1)
	local s2=tc:IsMSetable(true,nil,1)
	-- 若同时满足表侧攻击上级召唤（s1）与里侧守备上级盖放（s2），让玩家选择表示形式；选择攻击表示或不能盖放时执行上级召唤。
	if (s1 and s2 and Duel.SelectPosition(tp,tc,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)==POS_FACEUP_ATTACK) or not s2 then
		-- 忽略每回合通常召唤次数限制，以效果至少解放1只怪兽对 tc 进行上级召唤（表侧攻击表示）。
		Duel.Summon(tp,tc,true,nil,1)
	else
		-- 忽略每回合通常召唤次数限制，以效果至少解放1只怪兽对 tc 进行上级盖放（里侧守备表示）。
		Duel.MSet(tp,tc,true,nil,1)
	end
	-- 这个效果上级召唤的怪兽在这个回合不能解放。②：这张卡从场上送去墓地的场合发动。对方可以让这张卡的①的效果适用。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UNRELEASABLE_SUM)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD+RESET_PHASE+PHASE_END)
	e2:SetValue(1)
	tc:RegisterEffect(e2,true)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UNRELEASABLE_NONSUM)
	tc:RegisterEffect(e3,true)
end
-- ②效果的发动条件：确认这张卡送去墓地前的位置在场上（IsPreviousLocation(LOCATION_ONFIELD)）。
function s.sumcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- ②效果的必发目标函数：返回 true 并登记召唤操作信息。
function s.sumtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置②效果的操作信息：预计进行1只怪兽的通常召唤（CATEGORY_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- ②效果处理：若对方手卡有可适用①效果的怪兽且对方选择适用，则让对方从手卡选1只怪兽调用 s.summon 执行上级召唤或里侧盖放。
function s.sumop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断对方手卡是否存在满足 sumfilter 条件的怪兽，并询问对方是否适用本卡的①效果。
	if Duel.IsExistingMatchingCard(s.sumfilter,1-tp,LOCATION_HAND,0,1,nil,c) and Duel.SelectYesNo(1-tp,aux.Stringid(id,2)) then  --"是否使用「魔法卡「灵魂交错」」的效果？"
		-- 向对方发送选择要召唤的卡的提示信息（HINTMSG_SUMMON）。
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
		-- 让对方从自己手卡选择1只可通过本效果上级召唤的怪兽。
		local tc=Duel.SelectMatchingCard(1-tp,s.sumfilter,1-tp,LOCATION_HAND,0,1,1,nil,c):GetFirst()
		s.summon(e,1-tp,tc)
	end
end
