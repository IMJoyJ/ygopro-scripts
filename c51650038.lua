--マドルチェ・デセール
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：以包含「魔偶甜点」怪兽的场上2只效果怪兽为对象才能发动。那些效果怪兽回到手卡·额外卡组。那之后，可以把回去的怪兽的原本攻击力合计以下的攻击力的1只「魔偶甜点」怪兽从手卡·额外卡组特殊召唤。
-- ②：这张卡在墓地存在的状态，自己墓地的「魔偶甜点」卡回到卡组·额外卡组的场合才能发动。把这张卡作为自己场上1只超量怪兽的超量素材。
local s,id,o=GetID()
-- 初始化卡片效果，注册魔法·陷阱发动效果 e1（回收并特召）以及墓地诱发选发效果 e2（变为超量素材）
function s.initial_effect(c)
	-- ①：以包含「魔偶甜点」怪兽的场上2只效果怪兽为对象才能发动。那些效果怪兽回到手卡·额外卡组。那之后，可以把回去的怪兽的原本攻击力合计以下的攻击力的1只「魔偶甜点」怪兽从手卡·额外卡组特殊召唤。【真实缺陷/YGO402】e1 的 SetCategory 仅写了 CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_TOHAND，与 Operation 中调用 Duel.SendtoHand 不一致；应补充 CATEGORY_TOHAND。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tdtg)
	e1:SetOperation(s.tdop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，自己墓地的「魔偶甜点」卡回到卡组·额外卡组的场合才能发动。把这张卡作为自己场上1只超量怪兽的超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"变成超量素材"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_DECK)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.matcon)
	e2:SetTarget(s.mattg)
	e2:SetOperation(s.matop)
	c:RegisterEffect(e2)
end
-- 过滤可作为①效果对象的怪兽：须为表侧表示的效果怪兽，且非额外卡组怪兽可回到手卡或额外卡组怪兽可回到额外卡组，并能成为本效果对象
function s.tdfilter(c,e)
	return c:IsType(TYPE_EFFECT) and (not c:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK) and c:IsAbleToHand() or c:IsAbleToExtra()) and c:IsCanBeEffectTarget(e)
		and c:IsFaceup()
end
-- 过滤字段为「魔偶甜点」（0x71）的卡片
function s.filter(c,e)
	return c:IsSetCard(0x71)
end
-- 组合校验函数：要求所选的2张目标卡片组中至少包含1只「魔偶甜点」怪兽
function s.gcheck(g)
	return g:IsExists(s.filter,1,nil)
end
-- 过滤可通过①效果后续特殊召唤的怪兽：须为「魔偶甜点」怪兽、可以被本效果特殊召唤、攻击力不高于回去怪兽原本攻击力合计，且对应区域有可用空格
function s.spfilter(c,e,tp,atk)
	return c:IsSetCard(0x71) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and c:IsAttackBelow(atk)
		-- 判断手卡怪兽时检查自己主要怪兽区是否有至少1个空格
		and (c:IsLocation(LOCATION_HAND) and Duel.GetMZoneCount(tp)>0
			-- 判断额外卡组怪兽时检查自己额外卡组特殊召唤可用空格数是否大于0
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- ①效果的发动检查与目标选择函数：检查是否存在满足条件的2只效果怪兽（至少1只为「魔偶甜点」），让玩家选择并设定为对象及操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取双方主要怪兽区与额外怪兽区中所有符合 tdfilter 条件的效果怪兽组 g
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,e)
	if chk==0 then return g:CheckSubGroup(s.gcheck,2,2) end
	-- 向发动玩家发送提示信息“请选择要返回手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2)
	-- 将玩家选中的2只怪兽 sg 设定为当前连锁的对象卡片组
	Duel.SetTargetCard(sg)
	-- 设置当前连锁的操作信息，声明可能执行回卡组操作【缺陷提示】实际执行的是回手卡/回额外卡组（Duel.SendtoHand），此处仅设置 CATEGORY_TODECK 而未设置 CATEGORY_TOHAND（或按对象类型区分 CATEGORY_TOHAND/CATEGORY_TOEXTRA）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,sg,sg:GetCount(),0,0)
end
-- 过滤效果处理时仍有效且满足条件的对象怪兽：须与本效果有联系、表侧表示且仍为效果怪兽
function s.rtfilter(c,e)
	return c:IsRelateToEffect(e) and c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ①效果的处理函数：将仍有效的对象怪兽返回手卡（额外怪兽自动回额外卡组），计算成功返回手卡·额外卡组的怪兽原本攻击力合计，随后可选从手卡·额外卡组特殊召唤1只攻击力在该合计以下的「魔偶甜点」怪兽
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡片组，并过滤出仍与本效果有联系、表侧表示且为效果怪兽的卡片组 g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(s.rtfilter,nil,e)
	-- 将目标怪兽返回手卡（额外卡组怪兽由引擎自动送回额外卡组）。【真实缺陷/YGO402】发动型效果 e1 的 Operation 调用了 Duel.SendtoHand，但 SetCategory 未包含 CATEGORY_TOHAND（仅写了 CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON），可能导致依赖分类的效果判定或提示异常；应补充 CATEGORY_TOHAND。
	Duel.SendtoHand(g,nil,REASON_EFFECT)
	-- 获取上一步 Duel.SendtoHand 实际操作的卡片组 tg
	local tg=Duel.GetOperatedGroup()
	if tg:GetCount()==0 then return end
	local sg=tg:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_EXTRA)
	local atk=sg:GetSum(Card.GetBaseAttack)
	-- 判断手卡·额外卡组中是否存在符合 spfilter 条件的「魔偶甜点」怪兽，并询问发动玩家是否进行特殊召唤
	if Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,nil,e,tp,atk) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤？"
		-- 向发动玩家发送提示信息“是否要特殊召唤”对应的选怪提示“请选择要特殊召唤的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家从自己手卡·额外卡组中选择1只满足条件的「魔偶甜点」怪兽 ssg
		local ssg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_EXTRA,0,1,1,nil,e,tp,atk)
		if ssg:GetCount()>0 then
			-- 插入效果中断，使后续特殊召唤与前面的回手卡·回额外卡组视为不同时处理
			Duel.BreakEffect()
			-- 将选中的「魔偶甜点」怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(ssg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 过滤触发②效果的卡片：上一控制者为自己、上一位置为墓地、属于「魔偶甜点」字段且当前已回到卡组或额外卡组
function s.cfilter(c,e,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_GRAVE) and c:IsSetCard(0x71) and c:IsLocation(LOCATION_DECK+LOCATION_EXTRA)
end
-- ②效果的发动条件：事件卡组 eg 中存在至少1张符合 cfilter 条件的卡（自己墓地的「魔偶甜点」卡回到卡组·额外卡组）
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,e,tp)
end
-- 过滤自己场上可被叠放超量素材的怪兽：须为表侧表示的超量怪兽
function s.tgfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end
-- ②效果的发动检查与目标设置：确认自己场上有表侧表示超量怪兽且自身可作为超量素材，并声明离开墓地的操作信息
function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认自己场上有可成为目标的表侧超量怪兽且墓地的这张卡能成为超量素材
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,0,1,nil) and e:GetHandler():IsCanOverlay() end
	-- 设置操作信息：声明本效果将使墓地的这张卡离开墓地（CATEGORY_LEAVE_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：确认自身仍与效果有联系后，若自己场上仍有表侧表示超量怪兽且自身可作为素材，选其中1只将这张卡叠放为其超量素材
function s.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 再次检查自己场上是否存在表侧表示超量怪兽且这张卡是否仍可作为超量素材
	if Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,0,1,nil) and c:IsCanOverlay() then
		-- 向发动玩家发送提示信息“请选择表侧表示的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 让发动玩家从自己场上选择1只表侧表示的超量怪兽 tg（不取对象）
		local tg=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
		-- 对选中的超量怪兽显示选择提示动画
		Duel.HintSelection(tg)
		local tc=tg:GetFirst()
		-- 将墓地的这张卡作为选中的超量怪兽 tc 的超量素材叠放
		Duel.Overlay(tc,Group.FromCards(c))
	end
end
