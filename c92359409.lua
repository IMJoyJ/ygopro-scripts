--超弩級砲塔列車グスタフ・ロケット
-- 效果：
-- 10星怪兽×3
-- 「超重型炮塔列车 古斯塔夫火箭大炮」1回合1次也能丢弃1张手卡，在自己场上的「超重型炮塔列车 古斯塔夫最大炮」上面重叠来超量召唤。这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡持有超量素材，对方把怪兽的效果发动时才能发动。那个效果无效并破坏。那之后，给与对方1000伤害。
-- ②：自己结束阶段发动。这张卡1个超量素材取除或这张卡破坏。
local s,id,o=GetID()
-- 卡片初始化函数：关联「超重型炮塔列车 古斯塔夫最大炮」(56910167)，注册常规/重叠超量召唤手续与苏生限制，并注册①效果(e1)与②效果(e2)
function s.initial_effect(c)
	-- 记录本卡文本记载了「超重型炮塔列车 古斯塔夫最大炮」(56910167)的卡名
	aux.AddCodeList(c,56910167)
	aux.AddXyzProcedure(c,nil,10,3,s.ovfilter,aux.Stringid(id,0),3,s.xyzop)  --"是否在「超重型炮塔列车 古斯塔夫最大炮」上面重叠来超量召唤？"
	c:EnableReviveLimit()
	-- ①：这张卡持有超量素材，对方把怪兽的效果发动时才能发动。那个效果无效并破坏。那之后，给与对方1000伤害。（含“这个卡名的①的效果1回合只能使用1次。”的誓约限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.discon)
	e1:SetTarget(s.distg)
	e1:SetOperation(s.disop)
	c:RegisterEffect(e1)
	-- ②：自己结束阶段发动。这张卡1个超量素材取除或这张卡破坏。［缺陷(YGO402)：e2 的结算函数 rmop 会调用 Duel.Destroy(c,REASON_EFFECT) 破坏自身，但此处未设置 e2:SetCategory(CATEGORY_DESTROY)，会导致依赖 Effect:IsHasCategory 的检查漏判破坏分类，应补充 SetCategory(CATEGORY_DESTROY)］
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))  --"取除超量素材"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.rmcon)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
-- 重叠超量召唤的丢弃手卡过滤函数：判断手卡能否因特殊召唤原因(REASON_SPSUMMON)被丢弃
function s.cfilter(c)
	return c:IsDiscardable(REASON_SPSUMMON)
end
-- 重叠超量召唤的对象过滤函数：判断场上怪兽是否为表侧表示的「超重型炮塔列车 古斯塔夫最大炮」(56910167)
function s.ovfilter(c)
	return c:IsFaceup() and c:IsCode(56910167)
end
-- 重叠超量召唤的额外操作函数：检查本回合尚未以此法超量召唤且手卡有可丢弃的卡，丢弃1张手卡作为代价并注册本回合誓约标识
function s.xyzop(e,tp,chk)
	-- 检查发动条件(chk==0)：本回合未触发过本卡的重叠超量召唤标识(id)，且自己手卡存在可丢弃的卡片
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家从手卡选择1张满足条件的卡，以代价和丢弃原因(REASON_COST+REASON_DISCARD)丢弃
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST+REASON_DISCARD)
	-- 在玩家身上注册本卡卡号(id)的标识效果，持续到本回合结束阶段(RESET_PHASE+PHASE_END)且带誓约标志(EFFECT_FLAG_OATH)，实现「1回合1次」的重叠超量召唤限制
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,EFFECT_FLAG_OATH,1)
end
-- ①效果(e1)的发动条件：自身未处于战斗破坏确定状态、目标连锁效果可被无效、自身持有超量素材，且对方发动的是怪兽效果
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身未处于战斗破坏确定状态(STATUS_BATTLE_DESTROYED)，并且当前连锁ev的效果可以被无效(Duel.IsChainDisablable)
	return not c:IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainDisablable(ev)
		and c:GetOverlayCount()>0 and ep==1-tp and re:IsActiveType(TYPE_MONSTER)
end
-- ①效果(e1)的发动对象与操作信息设置：无条件可发动，声明无效分类；若对方发动效果的卡在场上/可破坏且与自身连锁相关，则追加声明破坏与1000点伤害分类
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：声明将无效对方发动的连锁卡(eg)的效果(CATEGORY_DISABLE)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置当前连锁的操作信息：声明将破坏对方发动效果的卡(eg)(CATEGORY_DESTROY)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
		-- 设置当前连锁的操作信息：声明将给予对方(1-tp)1000点效果伤害(CATEGORY_DAMAGE)
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
	end
end
-- ①效果(e1)的效果处理：无效对方连锁效果，若对方卡与该连锁相关且被成功破坏，则中断处理后给与对方1000伤害
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行无效对方连锁ev的效果，并检查发动该效果的卡是否仍与连锁ev保持联系(IsRelateToChain)
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToChain(ev)
		-- 破坏连锁ev的卡(eg)，并确认实际破坏数量不为0
		and Duel.Destroy(eg,REASON_EFFECT)~=0 then
		-- 中断当前效果处理(BreakEffect)，使后续伤害处理视为与破坏不同时发生（对应卡文“那之后”）
		Duel.BreakEffect()
		-- 以效果伤害(REASON_EFFECT)给与对方玩家(1-tp)1000点伤害
		Duel.Damage(1-tp,1000,REASON_EFFECT)
	end
end
-- ②效果(e2)的发动条件：仅在自己的回合触发
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为效果控制者(tp)
	return Duel.GetTurnPlayer()==tp
end
-- ②效果(e2)的效果处理：若自身持有超量素材且玩家选择取除，则取除1个超量素材；否则破坏自身。［缺陷(YGO402)：此处包含 Duel.Destroy(c,REASON_EFFECT) 破坏分支，但 e2 未设置 CATEGORY_DESTROY］
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡的超量素材数量是否大于0，并询问控制者是否选择取除1个超量素材
	if c:GetOverlayCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否取除超量素材？"
		c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	else
		-- 以效果原因(REASON_EFFECT)破坏这张卡自身。［缺陷(YGO402)：e2 缺少 SetCategory(CATEGORY_DESTROY)，依赖效果分类的判定无法识别此破坏操作，应在注册 e2 时补充 e2:SetCategory(CATEGORY_DESTROY)］
		Duel.Destroy(c,REASON_EFFECT)
	end
end
