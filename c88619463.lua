--黒の魔法神官
-- 效果：
-- 这张卡不能通常召唤。把自己场上2只6星以上的魔法师族怪兽解放的场合才能特殊召唤。
-- ①：陷阱卡发动时才能发动。这张卡在场上表侧表示存在的场合，那个发动无效并破坏。
function c88619463.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把自己场上2只6星以上的魔法师族怪兽解放的场合才能特殊召唤。（限制除自身特殊召唤手续外不能以其他方式特殊召唤）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 将特殊召唤条件设为 aux.FALSE，表示这张卡不能通过任何卡片效果从卡组·墓地等处特殊召唤（只能通过自身手续登场）
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	-- 这张卡不能通常召唤。把自己场上2只6星以上的魔法师族怪兽解放的场合才能特殊召唤。（从手卡进行的不入连锁特殊召唤手续）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c88619463.spcon)
	e2:SetTarget(c88619463.sptg)
	e2:SetOperation(c88619463.spop)
	c:RegisterEffect(e2)
	-- ①：陷阱卡发动时才能发动。这张卡在场上表侧表示存在的场合，那个发动无效并破坏。（【脚本缺陷 YGO402】第24行 e3:SetCategory(CATEGORY_NEGATE) 漏写了 CATEGORY_DESTROY，应改为 e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(88619463,0))  --"陷阱发动无效并破坏"
	e3:SetCategory(CATEGORY_NEGATE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c88619463.discon)
	e3:SetTarget(c88619463.distg)
	e3:SetOperation(c88619463.disop)
	c:RegisterEffect(e3)
end
-- 解放素材过滤函数：筛选6星以上的魔法师族怪兽（自己控制或表侧表示，兼顾对方场上可代替解放的怪兽场景）
function c88619463.rfilter(c,tp)
	return c:IsRace(RACE_SPELLCASTER) and c:IsLevelAbove(6) and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续的条件检查函数：检查场上是否存在2只符合条件且解放后能留出主怪兽区空位的魔法师族怪兽
function c88619463.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取可因特殊召唤原因解放的怪兽组并按魔法师族、6星以上过滤
	local rg=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c88619463.rfilter,nil,tp)
	-- 检查筛选后的卡片组中是否存在恰好2只怪兽，解放它们后自己主怪兽区仍有足够空位特殊召唤此卡
	return rg:CheckSubGroup(aux.mzctcheckrel,2,2,tp,REASON_SPSUMMON)
end
-- 特殊召唤手续的目标选择函数：让玩家选择2只符合条件的6星以上魔法师族怪兽作为解放素材并保存
function c88619463.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取可因特殊召唤原因解放的怪兽组并按魔法师族、6星以上过滤
	local rg=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c88619463.rfilter,nil,tp)
	-- 向玩家显示选择提示：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家选择2只符合条件且解放后能留出主怪兽区空位的怪兽（支持取消选择）
	local sg=rg:SelectSubGroup(tp,aux.mzctcheckrel,true,2,2,tp,REASON_SPSUMMON)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 特殊召唤手续的处理函数：将选中的2只怪兽解放并释放临时卡片组
function c88619463.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因（REASON_SPSUMMON）解放所选的2只怪兽
	Duel.Release(g,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- 效果①的发动条件函数：自身未被战斗破坏，对方或自己发动了陷阱卡且该连锁发动可被无效
function c88619463.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		-- 检查当前连锁是否为陷阱卡的卡片发动（EFFECT_TYPE_ACTIVATE+TYPE_TRAP）且可以被无效
		and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
-- 效果①的目标函数：设置无效发动的操作信息，若该陷阱卡可破坏且与连锁保持联系则登记破坏操作信息
function c88619463.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：即将使该陷阱卡的发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 登记操作信息：即将破坏该陷阱卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果①的处理函数：确认自身在场上表侧表示且与效果保持联系后，无效陷阱卡的发动并将其破坏
function c88619463.disop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsFacedown() or not e:GetHandler():IsRelateToEffect(e) then return end
	-- 使对应连锁编号的陷阱卡发动无效，若成功且原卡仍与该连锁保持联系则进入破坏流程
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 【真实缺陷 / YGO402】此处调用 Duel.Destroy(eg,REASON_EFFECT) 以效果破坏该陷阱卡，且 distg（第66行）也设置了 Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)，但第24行 e3:SetCategory(CATEGORY_NEGATE) 漏写了 CATEGORY_DESTROY。影响：依赖 e:IsHasCategory(CATEGORY_DESTROY) 的卡片效果或AI判定（如代破/破坏无效检测）将无法识别 e3 会进行破坏。正确写法：第24行改为 e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
