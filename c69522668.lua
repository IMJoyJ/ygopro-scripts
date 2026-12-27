--魔鍵変鬼－トランスフルミネ
-- 效果：
-- 「魔键」调整＋调整以外的通常怪兽1只以上
-- 这个卡名的②③的效果1回合各能使用1次。
-- ①：这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
-- ②：作为这张卡的同调素材的怪兽的属性是2种类以上的场合才能发动。从卡组选1张「魔键」魔法·陷阱卡在自己的魔法与陷阱区域盖放。
-- ③：持有和自己墓地的其中任意种的怪兽相同属性的怪兽由对方召唤·特殊召唤的场合才能发动。那些怪兽破坏。
function c69522668.initial_effect(c)
	-- 【真实脚本缺陷/YGO318】定义同调召唤手续：「魔键」调整＋调整以外的通常怪兽1只以上。但调整以外的素材过滤使用了 Card.IsType(TYPE_NORMAL)，应改用素材专用接口 Card.IsSynchroType(TYPE_NORMAL)，否则处于魔陷区等可当作同调素材的通常怪兽卡无法正确匹配。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x165),aux.NonTuner(aux.FilterBoolFunction(Card.IsType,TYPE_NORMAL)),1)
	c:EnableReviveLimit()
	-- ②效果的辅助持续效果：在自身同调召唤成功时，若素材属性检查结果为2种类以上，则注册带客户端提示的标识效果
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c69522668.matcon)
	e1:SetOperation(c69522668.matop)
	c:RegisterEffect(e1)
	-- ②效果的素材检查效果：在同调召唤时检查作为同调素材的怪兽的属性种类数是否为2种类以上，并将结果写入e1的Label
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetLabelObject(e1)
	e2:SetValue(c69522668.valcheck)
	c:RegisterEffect(e2)
	-- ①：这张卡在同1次的战斗阶段中最多2次可以向怪兽攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ②：作为这张卡的同调素材的怪兽的属性是2种类以上的场合才能发动。从卡组选1张「魔键」魔法·陷阱卡在自己的魔法与陷阱区域盖放。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(69522668,0))
	e4:SetCategory(CATEGORY_SSET)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,69522668)
	e4:SetCondition(c69522668.setcon)
	e4:SetTarget(c69522668.settg)
	e4:SetOperation(c69522668.setop)
	c:RegisterEffect(e4)
	-- ③：持有和自己墓地的其中任意种的怪兽相同属性的怪兽由对方召唤·特殊召唤的场合才能发动。那些怪兽破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(69522668,1))  --"破坏和自己墓地怪兽相同属性的怪兽"
	e5:SetCategory(CATEGORY_DESTROY)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCode(EVENT_SUMMON_SUCCESS)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,69522669)
	e5:SetCondition(c69522668.descon)
	e5:SetTarget(c69522668.destg)
	e5:SetOperation(c69522668.desop)
	c:RegisterEffect(e5)
	local e6=e5:Clone()
	e6:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e6)
end
-- e1条件函数：判断自身是否为同调召唤且素材检查标签e:GetLabel()等于1（属性种类≥2）
function c69522668.matcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) and e:GetLabel()==1
end
-- e1处理函数：为自身注册标识效果（69522668）并在客户端显示「同调素材的怪兽的属性是2种类以上」提示
function c69522668.matop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(69522668,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(69522668,2))  --"同调素材的怪兽的属性是2种类以上"
end
-- 素材属性过滤函数：筛选属性大于0（具有有效属性）的同调素材怪兽
function c69522668.attfilter(c,rc)
	return c:GetAttribute()>0
end
-- 同调素材检查函数：获取同调素材并过滤出有属性的怪兽，若不同属性种类数>=2则将e1的Label设为1，否则设为0
function c69522668.valcheck(e,c)
	local mg=c:GetMaterial()
	local fg=mg:Filter(c69522668.attfilter,nil,c)
	if fg:GetClassCount(Card.GetAttribute)>=2 then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
-- ②效果发动条件：检查自身是否带有同调素材属性2种类以上的标识效果（69522668）
function c69522668.setcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(69522668)~=0
end
-- 盖放过滤函数：筛选卡组中非场地魔法的「魔键」（0x165）魔法·陷阱卡且可以盖放的卡
function c69522668.setfilter(c)
	return c:IsSetCard(0x165) and c:IsType(TYPE_SPELL+TYPE_TRAP) and not c:IsType(TYPE_FIELD) and c:IsSSetable()
end
-- ②效果发动检查函数：检查卡组中是否存在可盖放的符合条件的「魔键」魔法·陷阱卡
function c69522668.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认卡组中存在至少1张符合setfilter条件的「魔键」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c69522668.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ②效果处理函数：从卡组选择1张符合条件的「魔键」魔法·陷阱卡盖放到自己的魔法与陷阱区域
function c69522668.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方玩家显示提示信息：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从卡组选择1张符合条件的「魔键」魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,c69522668.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选择的卡盖放到自己的魔法与陷阱区域
		Duel.SSet(tp,g:GetFirst())
	end
end
-- ③效果触发怪兽过滤函数：判断怪兽是否由对方召唤·特殊召唤，且自己墓地存在与其相同属性的怪兽
function c69522668.cfilter(c,tp)
	return c:IsSummonPlayer(1-tp)
		-- 检查自己墓地是否存在至少1张与该怪兽属性相同的卡
		and Duel.IsExistingMatchingCard(Card.IsAttribute,tp,LOCATION_GRAVE,0,1,nil,c:GetAttribute())
end
-- ③效果发动条件：检查本次召唤·特殊召唤的卡片组eg中是否存在符合cfilter条件的怪兽
function c69522668.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c69522668.cfilter,1,nil,tp)
end
-- ③效果发动检查与信息设置函数：筛选触发的对方怪兽并设为连锁对象（不取对象广义目标），设置破坏操作信息
function c69522668.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=eg:Filter(c69522668.cfilter,nil,tp)
	-- 将筛选出的符合条件的对方怪兽设为连锁处理对象
	Duel.SetTargetCard(g)
	-- 设置连锁操作信息：本次效果将破坏（CATEGORY_DESTROY）筛选出的怪兽组
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ③效果处理函数：获取仍与效果有联系的目标怪兽并全部破坏
function c69522668.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的目标卡片组并过滤出仍与效果e有联系的怪兽
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if g:GetCount()>0 then
		-- 将符合条件的对方怪兽以效果破坏（REASON_EFFECT）
		Duel.Destroy(g,REASON_EFFECT)
	end
end
