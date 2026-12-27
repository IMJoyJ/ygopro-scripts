--竜都アトランティス
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：只要场上有着有「龙都 亚特兰蒂斯」的卡名记述的怪兽存在，双方的手卡·场上的怪兽的等级下降1星。
-- ②：只要这张卡在场地区域存在，可以让自己把「泰达路斯」连接怪兽连接召唤的场合需要的连接素材数值减少1数值，连接素材的条件减少1只数量。
-- ③：这张卡在墓地存在，自己场上有「海」存在的场合才能发动。这张卡在自己场上表侧表示放置。
local s,id,o=GetID()
-- 初始化卡片效果：注册卡名记述列表、场地发动空效果、①降星永续效果、②减少「泰达路斯」连接素材标记效果、③墓地放置效果。（静态分析 YGO259 提示缺少字段 0x1e5 属误报/合法惯用法：e3 注册自定义玩家目标效果代码 id=38391684，由各「泰达路斯」连接怪兽自身脚本反向检测以减少素材，无需直接引用 0x1e5。）
function s.initial_effect(c)
	-- 注册本卡记述的卡名列表：包含「龙都 亚特兰蒂斯」（38391684）与「海」（22702055）
	aux.AddCodeList(c,38391684,22702055)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要场上有着有「龙都 亚特兰蒂斯」的卡名记述的怪兽存在，双方的手卡·场上的怪兽的等级下降1星。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_LEVEL)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,LOCATION_HAND+LOCATION_MZONE)
	e2:SetCondition(s.lvcon)
	e2:SetValue(-1)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在场地区域存在，可以让自己把「泰达路斯」连接怪兽连接召唤的场合需要的连接素材数值减少1数值，连接素材的条件减少1只数量。（通过自定义玩家效果代码 id 供「泰达路斯」连接怪兽检测）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(id)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTargetRange(1,0)
	c:RegisterEffect(e3)
	-- ③：这张卡在墓地存在，自己场上有「海」存在的场合才能发动。这张卡在自己场上表侧表示放置。（带卡名1回合1次限制）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"放置"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id)
	e4:SetCondition(s.ftcon)
	e4:SetTarget(s.fttg)
	e4:SetOperation(s.ftop)
	c:RegisterEffect(e4)
end
-- ①效果的过滤函数：判定卡 c 是否为表侧表示且卡文记述有「龙都 亚特兰蒂斯」（38391684）
function s.lvfilter(c)
	-- 返回 c 是否表侧表示且记述了卡号 38391684
	return c:IsFaceup() and aux.IsCodeListed(c,38391684)
end
-- ①效果的适用条件：检查双方怪兽区是否存在符合 s.lvfilter 的怪兽
function s.lvcon(e)
	-- 检索双方怪兽区是否存在至少1只满足 s.lvfilter 的表侧表示怪兽
	return Duel.IsExistingMatchingCard(s.lvfilter,e:GetHandlerPlayer(),LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- ③效果的辅助过滤函数：判定卡 c 是否为场上表侧表示的「海」（22702055）
function s.cfilter(c)
	return c:IsCode(22702055) and c:IsFaceup()
end
-- ③效果的发动条件：自己场上有表侧表示的「海」或当前场地环境被视为自己场上的「海」
function s.ftcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在表侧的卡号 22702055 或 Duel.IsEnvironment(22702055,tp) 成立
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil) or Duel.IsEnvironment(22702055,tp)
end
-- ③效果的发动合法性检查：确认自身未被宣言禁止且满足自己场上的唯一性限制
function s.fttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsForbidden() and e:GetHandler():CheckUniqueOnField(tp) end
end
-- ③效果的处理函数：确认自身仍与本连锁有联系且不受王家长眠之谷影响时，将自己场地区现有卡片送墓后把这张卡表侧表示放置到场地区域
function s.ftop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前连锁有联系且未被王家长眠之谷（EFFECT_NECRO_VALLEY）等效果阻止移动
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 获取自己场地区域（LOCATION_SZONE 序号 5）当前存在的场地魔法卡
		local fc=Duel.GetFieldCard(tp,LOCATION_SZONE,5)
		if fc then
			-- 若场地区域已有卡片，则以规则原因（REASON_RULE）将其送去墓地
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 中断当前效果处理，使旧场地送墓与本卡放置视为不同时处理
			Duel.BreakEffect()
		end
		-- 将这张卡表侧表示（POS_FACEUP）放置到自己的场地区域并立即适用效果
		Duel.MoveToField(c,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
	end
end
