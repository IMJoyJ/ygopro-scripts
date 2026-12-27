--原質の円環炉
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上1个超量素材取除。取除的超量素材被送去自己墓地的场合，可以再把那张卡在自己场上盖放。
local s,id,o=GetID()
-- 初始化「原质圆环炉」的效果：注册①效果（发动卡）并设置同名卡1回合只能发动1张的誓约限制
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上1个超量素材取除。取除的超量素材被送去自己墓地的场合，可以再把那张卡在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_SSET+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 效果①的发动检测与目标函数：检查自己场上是否存在可由效果取除的超量素材
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测当前自己场上是否至少有1个超量素材可因效果被取除
	if chk==0 then return Duel.CheckRemoveOverlayCard(tp,1,0,1,REASON_EFFECT) end
end
-- 效果①的处理函数：选择自己场上1只怪兽取除1个超量素材；若取除的卡被送去自己墓地且不受王家长眠之谷影响，可选择将其盖放到自己场上（怪兽以里侧守备特殊召唤并确认，魔陷直接盖放）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向操作玩家发出提示：请选择要取除超量素材的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DEATTACHFROM)  --"请选择要取除超量素材的怪兽"
	-- 从自己怪兽区选择1只能够因效果取除至少1个超量素材的怪兽
	local sg=Duel.SelectMatchingCard(tp,Card.CheckRemoveOverlayCard,tp,LOCATION_MZONE,0,1,1,nil,tp,1,REASON_EFFECT)
	if sg:GetCount()==0 then return end
	-- 【真实缺陷/LUA108】Card.RemoveOverlayCard 在 ocgcore/libcard.cpp 中返回实际取除数量的整数（失败时返回 0），而 Lua 中 0 也视为真值；若连锁处理中因超量素材已被移光或替换效果导致实际取除 0 个（见 operations.cpp），该 if 仍会误入 then 分支，并使 Duel.GetOperatedGroup() 读到空组或此前操作的残留卡组；正确写法应补充比较 ~=0（或 >0）
	if sg:GetFirst():RemoveOverlayCard(tp,1,1,REASON_EFFECT) then
		-- 获取上一次取除超量素材操作实际处理的卡片组中的第一张卡
		local tc=Duel.GetOperatedGroup():GetFirst()
		-- 判断取除的那张卡是否存在、控制者为自己、位于自己墓地，且满足王家长眠之谷过滤条件（未受封墓影响或当前可被无效）
		if tc and tc:IsControler(tp) and tc:IsLocation(LOCATION_GRAVE) and aux.NecroValleyFilter()(tc) then
			-- 若取除的卡是怪兽卡且自己怪兽区仍有空位
			if tc:IsType(TYPE_MONSTER) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
				-- 询问玩家是否要把那张卡盖放到自己场上（以里侧守备表示特殊召唤）
				and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否把那张卡盖放？"
				-- 中断效果处理，使盖放与前面的取除视为不同时处理
				Duel.BreakEffect()
				-- 将那张怪兽卡以里侧守备表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
				-- 向对方确认里侧守备表示特殊召唤的怪兽
				Duel.ConfirmCards(1-tp,tc)
			-- 否则若那张卡是场地魔法或自己魔陷区仍有空位
			elseif (tc:IsType(TYPE_FIELD) or Duel.GetLocationCount(tp,LOCATION_SZONE)>0)
				-- 确认该卡可以盖放后，询问玩家是否将其盖放到自己场上
				and tc:IsSSetable() and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否把那张卡盖放？"
				-- 中断效果处理，使盖放与前面的取除视为不同时处理
				Duel.BreakEffect()
				-- 将该魔法·陷阱卡盖放到自己的魔法与陷阱区域（或场地区域）
				Duel.SSet(tp,tc)
			end
		end
	end
end
